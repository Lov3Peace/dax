import { describe, expect, test } from "vitest";
import User from "../storage/models/user.js";

describe("Test User Settings", () => {
	test("New users receive all 13 settings categories", () => {
		const user = new User();

		const categories = [
			"general",
			"appearance",
			"workspace",
			"identity",
			"discovery",
			"collaboration",
			"connections",
			"communication",
			"notifications",
			"privacy",
			"focus",
			"accessibility",
			"security",
		];

		for (const category of categories) {
			expect(user.get(`settings.${category}`)).toBeDefined();
		}
	});

	test("New users receive default preferences", () => {
		const user = new User();

		expect(user.settings?.general?.language).toBe("en");
		expect(user.settings?.appearance?.theme).toBe("dark");
		expect(user.settings?.notifications?.enabled).toBe(true);
		expect(user.settings?.discovery?.openToOpportunities).toBe(false);
		expect(user.settings?.focus?.enabled).toBe(false);
		expect(user.settings?.accessibility?.textScale).toBe(1.0);
	});

	test("Custom preferences are preserved", () => {
		const user = new User({
			settings: {
				appearance: {
					theme: "light",
				},
				notifications: {
					enabled: false,
				},
			},
		});

		expect(user.settings?.appearance?.theme).toBe("light");
		expect(user.settings?.notifications?.enabled).toBe(false);
	});

	test("Missing preferences receive default values", () => {
		const user = User.hydrate({
			settings: {
				appearance: {
					theme: "light",
				},
			},
		});

		expect(user.settings?.appearance?.theme).toBe("light");
		expect(user.settings?.appearance?.density).toBe("compact");
		expect(user.settings?.general?.language).toBe("en");
	});

	test("User preferences remain independent", () => {
		const firstUser = new User();
		const secondUser = new User();

		firstUser.set("settings.appearance.theme", "light");

		expect(firstUser.settings?.appearance?.theme).toBe("light");
		expect(secondUser.settings?.appearance?.theme).toBe("dark");
	});

	test("Invalid theme preferences are rejected", () => {
		const user = new User({
			settings: {
				appearance: {
					theme: "invalid",
				},
			},
		});

		const error = user.validateSync();

		expect(error?.errors["settings.appearance.theme"]).toBeDefined();
	});
});

describe("Test Settings Validation", () => {
	test.each([
		["general.dateFormat", "invalid"],
		["appearance.theme", "purple"],
		["appearance.density", "invalid"],
		["collaboration.projectInvitations", "invalid"],
		["connections.connectionRequests", "invalid"],
		["communication.groupInvitations", "invalid"],
		["privacy.profileVisibility", "invalid"],
		["collaboration.weeklyAvailability", -1],
		["collaboration.weeklyAvailability", 169],
		["accessibility.textScale", 0.7],
		["accessibility.textScale", 2.1],
		["focus.quietHours.start", "25:00"],
		["focus.quietHours.end", "12:60"],
	])("Rejects invalid preference: %s = %s", async (path, value) => {
		const user = new User();
		const fullPath = `settings.${path}`;

		user.set(fullPath, value);

		await expect(
			user.validate([fullPath]),
		).rejects.toThrow();
	});

	test.each([
		["general.dateFormat", "YYYY-MM-DD"],
		["appearance.theme", "system"],
		["appearance.density", "comfortable"],
		["collaboration.projectInvitations", "nobody"],
		["connections.connectionRequests", "nobody"],
		["communication.groupInvitations", "everyone"],
		["privacy.profileVisibility", "private"],
		["collaboration.weeklyAvailability", 0],
		["collaboration.weeklyAvailability", 168],
		["accessibility.textScale", 0.8],
		["accessibility.textScale", 2.0],
		["focus.quietHours.start", "00:00"],
		["focus.quietHours.end", "23:59"],
	])("Accepts valid preference: %s = %s", async (path, value) => {
		const user = new User();
		const fullPath = `settings.${path}`;

		user.set(fullPath, value);

		await expect(
			user.validate([fullPath]),
		).resolves.toBeUndefined();
	});
});

