import mongoose from "mongoose";
import { v4 as uuidv4 } from "uuid";

const userSchema = new mongoose.Schema({
  username: { type: String, required: true, unique: true },
  password: { type: String, required: true, unique: false },
  refreshToken: { type: String, required: true, unique: true },
  email: { type: String, required: true, unique: true },
  isAdmin: { type: Boolean, required: true, default: false },
  roles: { type: Array, required: true, default: [] },
  skills: { type: Array },
  projects: { type: Array, required: true, default: [] },
  online: { type: Boolean, required: true },
  lastSeen: { type: Date, default: null },
  profile: {
    bio: { type: String, default: "" },
    emblem: { type: String, default: "starter" },
    title: { type: String, default: "" },
    titles: { type: [String], default: [] },
    crests: { type: [String], default: [] },
    badges: { type: [String], default: [] },
    showcase: { type: [String], default: [] },
    goals: { type: [String], default: [] },
  },
  settings: {
    general: {
      language: { type: String, default: "en" },
      timezone: { type: String, default: "system" },
      dateFormat: { type: String, default: "MM/DD/YYYY" },
      landingPage: { type: String, default: "dashboard" },
    },

    appearance: {
      theme: {
        type: String,
        enum: ["dark", "light", "system"],
        default: "dark",
      },
      accentColor: { type: String, default: "purple" },
      density: { type: String, default: "compact" },
      animations: { type: Boolean, default: true },
    },

    workspace: {
      rememberLayout: { type: Boolean, default: true },
      defaultProjectView: { type: String, default: "board" },
      showActivityFeed: { type: Boolean, default: true },
    },

    identity: {
      showBadges: { type: Boolean, default: true },
      showCrests: { type: Boolean, default: true },
      showSkills: { type: Boolean, default: true },
      showGoals: { type: Boolean, default: true },
      showShowcase: { type: Boolean, default: true },
    },

    discovery: {
      availableForCollaboration: { type: Boolean, default: false },
      openToOpportunities: { type: Boolean, default: false },
      projectRecommendations: { type: Boolean, default: true },
      preferredIndustries: { type: [String], default: [] },
      preferredProjectStages: { type: [String], default: [] },
    },

    collaboration: {
      preferredRoles: { type: [String], default: [] },
      projectInvitations: { type: String, default: "connections" },
      weeklyAvailability: { type: Number, default: 0 },
    },

    connections: {
      connectionRequests: { type: String, default: "everyone" },
      suggestedConnections: { type: Boolean, default: true },
      showMutualConnections: { type: Boolean, default: true },
    },

    communication: {
      readReceipts: { type: Boolean, default: true },
      typingIndicators: { type: Boolean, default: true },
      groupInvitations: { type: String, default: "connections" },
      messagePreviews: { type: Boolean, default: true },
    },

    notifications: {
      enabled: { type: Boolean, default: true },
      desktop: { type: Boolean, default: true },
      sounds: { type: Boolean, default: true },
      messages: { type: Boolean, default: true },
      connections: { type: Boolean, default: true },
      projectUpdates: { type: Boolean, default: true },
      opportunities: { type: Boolean, default: true },
    },

    privacy: {
      profileVisibility: { type: String, default: "everyone" },
      showOnlineStatus: { type: Boolean, default: true },
      showLastSeen: { type: Boolean, default: true },
      searchDiscoverability: { type: Boolean, default: true },
    },

    focus: {
      enabled: { type: Boolean, default: false },
      quietHours: {
        enabled: { type: Boolean, default: false },
        start: { type: String, default: "22:00" },
        end: { type: String, default: "07:00" },
      },
    },

    accessibility: {
      reducedMotion: { type: Boolean, default: false },
      highContrast: { type: Boolean, default: false },
      textScale: { type: Number, default: 1.0 },
    },

    security: {
      loginAlerts: { type: Boolean, default: true },
    },
  },
});

export default mongoose.model("user", userSchema);
