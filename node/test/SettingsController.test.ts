import { vi, describe, expect, test, beforeEach } from "vitest";
import User from "../storage/models/user.js";
import { retrieveUserSettings } from "../controllers/settingsController.ts";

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
