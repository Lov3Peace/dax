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

