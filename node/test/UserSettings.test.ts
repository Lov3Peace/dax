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

