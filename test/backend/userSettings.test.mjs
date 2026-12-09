import { test } from "node:test";
import assert from "node:assert/strict";
import User from "../../node/storage/models/user.js";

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
    assert.ok(user.settings[category]);
  }
});

test("New users receive default preferences", () => {
  const user = new User();

  assert.equal(user.settings.general.language, "en");
  assert.equal(user.settings.appearance.theme, "dark");
  assert.equal(user.settings.notifications.enabled, true);
  assert.equal(user.settings.discovery.openToOpportunities, false);
  assert.equal(user.settings.focus.enabled, false);
  assert.equal(user.settings.accessibility.textScale, 1.0);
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

  assert.equal(user.settings.appearance.theme, "light");
  assert.equal(user.settings.notifications.enabled, false);
});

test("Missing preferences receive default values", () => {
  const user = User.hydrate({
    settings: {
      appearance: {
        theme: "light",
      },
    },
  });

  assert.equal(user.settings.appearance.theme, "light");
  assert.equal(user.settings.appearance.accentColor, "purple");
  assert.equal(user.settings.general.language, "en");
});

test("User preferences remain independent", () => {
  const firstUser = new User();
  const secondUser = new User();

  firstUser.settings.appearance.theme = "light";

  assert.equal(firstUser.settings.appearance.theme, "light");
  assert.equal(secondUser.settings.appearance.theme, "dark");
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

  assert.ok(error?.errors["settings.appearance.theme"]);
});
