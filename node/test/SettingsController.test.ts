import { vi, describe, expect, test, beforeEach } from "vitest";
import User from "../storage/models/user.js";
import { retrieveUserSettings, updateUserSetting, } from "../controllers/settingsController.ts";


describe("Test retrieveUserSettings", () => {
	const findOne = vi.spyOn(User, "findOne");
	const findById = vi.spyOn(User, "findById");
	const bulkWrite = vi.spyOn(User, "bulkWrite");

	const mockQuery = (result: unknown) => ({
		select: vi.fn().mockReturnValue({
			lean: vi.fn().mockResolvedValue(result),
		}),
	});

	const createUser = () => new User().toObject();

	beforeEach(() => {
		vi.resetAllMocks();
	});

	test("Returns null when user is not found", async () => {
		findOne.mockReturnValue(mockQuery(null) as any);

		const result = await retrieveUserSettings("PrimeApe");

		expect(result).toBeNull();
		expect(findOne).toHaveBeenCalledWith({
			username: "PrimeApe",
		});
		expect(bulkWrite).not.toHaveBeenCalled();
	});

	test("Complete settings require no database updates", async () => {
		const user = createUser();

		findOne.mockReturnValue(mockQuery(user) as any);

		const result = await retrieveUserSettings("PrimeApe");

		expect(result).toEqual(user.settings);
		expect(bulkWrite).not.toHaveBeenCalled();
		expect(findById).not.toHaveBeenCalled();
	});

	test("Initializes settings for existing users", async () => {
		const user = createUser();

		findOne.mockReturnValue(
			mockQuery({ _id: user._id }) as any,
		);

		bulkWrite.mockResolvedValue({} as any);
		findById.mockReturnValue(mockQuery(user) as any);

		const result = await retrieveUserSettings("PrimeApe");

		expect(bulkWrite).toHaveBeenCalledTimes(1);
		expect(bulkWrite).toHaveBeenCalledWith(
			expect.arrayContaining([
				{
					updateOne: {
						filter: {
							_id: user._id,
							"settings.appearance.theme": { $exists: false },
						},
						update: {
							$set: {
								"settings.appearance.theme": "dark",
							},
						},
					},
				},
			]),
		);

		expect(result).toEqual(user.settings);
	});

	test("Initializes only missing preferences", async () => {
		const user = createUser();

		const partialDocument = new User();
		partialDocument._id = user._id;
		partialDocument.set("settings.appearance.density", undefined);
		const partialUser = partialDocument.toObject();

		findOne.mockReturnValue(mockQuery(partialUser) as any);
		bulkWrite.mockResolvedValue({} as any);
		findById.mockReturnValue(mockQuery(user) as any);

		const result = await retrieveUserSettings("PrimeApe");

		expect(bulkWrite).toHaveBeenCalledWith([
			{
				updateOne: {
					filter: {
						_id: user._id,
						"settings.appearance.density": { $exists: false },
					},
					update: {
						$set: {
							"settings.appearance.density": "compact",
						},
					},
				},
			},
		]);

		expect(result).toEqual(user.settings);
	});

	test("Preserves customized preferences", async () => {
		const document = new User();

		document.set("settings.appearance.theme", "light");
		document.set("settings.notifications.enabled", false);

		const user = document.toObject();

		findOne.mockReturnValue(mockQuery(user) as any);

		const result = await retrieveUserSettings("PrimeApe");

		expect(result?.appearance?.theme).toBe("light");
		expect(result?.notifications?.enabled).toBe(false);
		expect(bulkWrite).not.toHaveBeenCalled();
	});

	test("Propagates database errors", async () => {
		findOne.mockReturnValue({
			select: vi.fn().mockReturnValue({
				lean: vi.fn().mockRejectedValue(new Error("DB error")),
			}),
		} as any);

		await expect(
			retrieveUserSettings("PrimeApe"),
		).rejects.toThrow("DB error");

		expect(bulkWrite).not.toHaveBeenCalled();
	});
});

describe("Test updateUserSetting", () => {
	const findOneAndUpdate = vi.spyOn(User, "findOneAndUpdate");

	beforeEach(() => {
		vi.resetAllMocks();
	});

	test("Successfully updates a user preference", async () => {
		const user = new User();

		user.set("settings.appearance.theme", "light");

		findOneAndUpdate.mockReturnValue({
			select: vi.fn().mockResolvedValue(user),
		} as any);

		const result = await updateUserSetting(
			"PrimeApe",
			"appearance.theme",
			"light",
		);

		expect(findOneAndUpdate).toHaveBeenCalledWith(
			{ username: "PrimeApe" },
			{ $set: { "settings.appearance.theme": "light" } },
			{ new: true, runValidators: true },
		);

		expect(result?.appearance?.theme).toBe("light");
	});

	test("Returns null when user is not found", async () => {
		findOneAndUpdate.mockReturnValue({
			select: vi.fn().mockResolvedValue(null),
		} as any);

		const result = await updateUserSetting(
			"PrimeApe",
			"appearance.theme",
			"light",
		);

		expect(result).toBeNull();
	});

	test.each([
		"appearance.accentColor",
		"password",
		"appearance",
		"",
	])("Rejects invalid settings path: %s", async (path) => {
		await expect(
			updateUserSetting("PrimeApe", path, "invalid"),
		).rejects.toThrow("Invalid settings path");

		expect(findOneAndUpdate).not.toHaveBeenCalled();
	});

	test.each([
		["appearance.theme", 123, "Expected a string"],
		["notifications.enabled", "false", "Expected a boolean"],
		["accessibility.textScale", "1.2", "Expected a valid number"],
		["accessibility.textScale", NaN, "Expected a valid number"],
		["accessibility.textScale", Infinity, "Expected a valid number"],
		["discovery.preferredIndustries", "Technology", "Expected an array of strings"],
		["discovery.preferredIndustries", [123], "Expected an array of strings"],
	])("Rejects invalid value types for %s", async (path, value, error) => {
		await expect(
			updateUserSetting("PrimeApe", path, value),
		).rejects.toThrow(error);

		expect(findOneAndUpdate).not.toHaveBeenCalled();
	});

	test("Preserves unrelated preferences", async () => {
		const user = new User();

		user.set("settings.appearance.theme", "light");
		user.set("settings.notifications.enabled", false);

		findOneAndUpdate.mockReturnValue({
			select: vi.fn().mockResolvedValue(user),
		} as any);

		const result = await updateUserSetting(
			"PrimeApe",
			"appearance.theme",
			"light",
		);

		expect(result?.appearance?.theme).toBe("light");
		expect(result?.notifications?.enabled).toBe(false);

		expect(findOneAndUpdate).toHaveBeenCalledWith(
			{ username: "PrimeApe" },
			{ $set: { "settings.appearance.theme": "light" } },
			{ new: true, runValidators: true },
		);
	});

	test("Propagates database errors", async () => {
		findOneAndUpdate.mockReturnValue({
			select: vi.fn().mockRejectedValue(new Error("DB error")),
		} as any);

		await expect(
			updateUserSetting("PrimeApe", "appearance.theme", "light"),
		).rejects.toThrow("DB error");
	});

	test.each(["", " ", null, undefined, {}])(
		"Rejects invalid username: %s",
		async (username) => {
			await expect(
				updateUserSetting(
					username as string,
					"appearance.theme",
					"light",
				),
			).rejects.toThrow("Invalid username");

			expect(findOneAndUpdate).not.toHaveBeenCalled();
		},
	);

	test.each([" ", null, undefined, {}])(
		"Rejects malformed settings path: %s",
		async (path) => {
			await expect(
				updateUserSetting("PrimeApe", path as string, "light"),
			).rejects.toThrow("Invalid settings path");

			expect(findOneAndUpdate).not.toHaveBeenCalled();
		},
	);
});
