import User from "../storage/models/user.js";

export const retrieveUserSettings = async (username: string) => {
	const user = await User.findOne({ username })
		.select("settings")
		.lean();

	if (!user) return null;

	const defaults = new User();

	const missingPaths = Object.keys(User.schema.paths).filter(
		(path) =>
			path.startsWith("settings.") &&
			path.split(".").reduce<any>(
				(value, key) => value?.[key],
				user,
			) === undefined,
	);

	if (!missingPaths.length) return user.settings;

	await User.bulkWrite(
		missingPaths.map((path) => ({
			updateOne: {
				filter: {
					_id: user._id,
					[path]: { $exists: false },
				},
				update: {
					$set: { [path]: defaults.get(path) },
				},
			},
		})),
	);

	const updatedUser = await User.findById(user._id)
		.select("settings")
		.lean();

	return updatedUser?.settings ?? null;
};

export const updateUserSetting = async (
	username: string,
	path: string,
	value: unknown,
) => {

	if (typeof username !== "string" || !username.trim()) {
		throw new Error("Invalid username");
	}

	if (typeof path !== "string" || !path.trim()) {
		throw new Error("Invalid settings path");
	}

	const fullPath = `settings.${path}`;
	const schemaPath = User.schema.path(fullPath);

	if (!schemaPath) {
		throw new Error("Invalid settings path");
	}

	switch (schemaPath.instance) {
		case "String":
			if (typeof value !== "string") {
				throw new Error("Expected a string");
			}
			break;

		case "Boolean":
			if (typeof value !== "boolean") {
				throw new Error("Expected a boolean");
			}
			break;

		case "Number":
			if (typeof value !== "number" || !Number.isFinite(value)) {
				throw new Error("Expected a valid number");
			}
			break;

		case "Array":
			if (
				!Array.isArray(value) ||
				!value.every((item) => typeof item === "string")
			) {
				throw new Error("Expected an array of strings");
			}
			break;

		default:
			throw new Error("Unsupported settings type");
	}

	const user = await User.findOneAndUpdate(
		{ username },
		{ $set: { [fullPath]: value } },
		{ new: true, runValidators: true },
	).select("settings");

	return user?.toObject().settings ?? null;
};
