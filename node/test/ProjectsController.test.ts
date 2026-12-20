import { vi, describe, expect, test } from "vitest";
// import * as functions from "../controllers/projectsController.ts";
import { beforeEach } from "node:test";
import { pgClient } from "../server.js";
import * as projectsController from "../controllers/projectsController.ts";

vi.mock("../server.js", () => ({
  pgClient: { query: vi.fn() },
}));
describe("Test getProjectData", () => {
  beforeEach(() => {
    vi.resetAllMocks();
  });
  test("Successful Res", async () => {
    // Setup
    const rows = [{ id: 1, title: "Project" }];
    const res = { status: vi.fn().mockReturnThis(), json: vi.fn() };
    const req = { body: { pids: ["1"] } };
    vi.mocked(pgClient.query).mockReturnValue({ rows: rows });
    // Act
    await projectsController.getProjectData(req, res);
    // Check
    expect(res.status).toHaveBeenCalledWith(200);
    expect(res.json).toHaveBeenCalledWith({
      res: rows,
      succes: true,
      error: "",
    });
  });

  test("Error Res", () => {
    // Setup
    // Act
    // Check
  });
});
