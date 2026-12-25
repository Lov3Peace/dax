import { vi, describe, expect, test } from "vitest";
// import * as functions from "../controllers/projectsController.ts";
import { beforeEach } from "vitest";
import { pgClient } from "../server.js";
import * as projectsController from "../controllers/projectsController.ts";

// Mock the Server Module to Mock pgClient and query Function
vi.mock("../server.js", () => ({
  pgClient: { query: vi.fn() },
}));

describe("Test getProjectData", () => {
  // Reset All Mocks Before Starting the Next Test (to clear any changes)
  beforeEach(() => {
    vi.resetAllMocks();
  });

  test("Successful Res", async () => {
    // Setup
    const rows = [{ id: 1, title: "Project" }];
    const res = { status: vi.fn().mockReturnThis(), json: vi.fn() };
    const req = { body: { pids: ["1"] } };
    vi.mocked(pgClient.query)
      .mockResolvedValueOnce({ rows: [] }) // BEGIN
      .mockResolvedValueOnce({ rows: rows }); // SELECT
    // Act
    await projectsController.getProjectData(req, res);
    // Check
    expect(res.status).toHaveBeenCalledWith(200);
    expect(res.json).toHaveBeenCalledWith({
      res: rows,
      success: true,
      error: "",
    });
  });

  test("Error Res on Bad Request", async () => {
    // Setup
    const req = { body: { pids: "hello" } };
    const res = { status: vi.fn().mockReturnThis(), json: vi.fn() };
    vi.mocked(pgClient.query);
    // Act
    await projectsController.getProjectData(req, res);
    // Check
    expect(res.status).toHaveBeenCalledWith(400);
  });

  test("Error Res on Bad Query", async () => {
    // Setup
    const req = { body: { pids: ["1"] } };
    const res = { status: vi.fn().mockReturnThis(), json: vi.fn() };
    vi.mocked(pgClient.query)
      .mockResolvedValueOnce({ rows: [] }) // BEGIN
      .mockRejectedValueOnce(Error("DB error")) // SELECT
      .mockResolvedValueOnce({ rows: [] }); // ROLLBACK
    // Act
    await projectsController.getProjectData(req, res);
    // Check
    expect(res.status).toHaveBeenCalledWith(500);
  });
});
