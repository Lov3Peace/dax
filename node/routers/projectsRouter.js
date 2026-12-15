import {
  getProjectsCategoryAssets,
  getProjectPosts,
  createNewProject,
} from "../controllers/projectsController.js";
import {
  getProjectIds,
  getProjectData,
} from "../controllers/projectsController.ts";
import Router from "express";

const projectsRouter = Router();

projectsRouter.get("/projectsCategoryAssets", getProjectsCategoryAssets);
projectsRouter.get("/projectPosts/:category", getProjectPosts);
projectsRouter.post("/createNewProject", createNewProject);
projectsRouter.get("/userPids", getProjectIds);
projectsRouter.post("/projectDataByPids", getProjectData);

export default projectsRouter;
