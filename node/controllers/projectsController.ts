import { minioClient } from "../clients/minio.js";
import { io, pgClient } from "../server.js";
import { logger } from "../log.js";
import format from "pg-format";
import categoriesJson from "../storage/models/projectCategories.json" with { type: "json" };

interface ProjectRes {
  res: any;
  success: boolean;
  error: string;
}
// Update Project Categories List on Server Startup
export const updateProjectCategoriesCollection = async function () {
  // const categories = await ProjectCategories.find({});
  const bucketStream = minioClient.listObjectsV2(
    "carbon-assets",
    "images",
    true,
  );
  // Get blobs from minio bucket for category name, image path, and route
  bucketStream.on("data", async function (obj) {
    const name = obj.name ?? "";
    // Create category name value using file name
    const fileExtReg = /\.\w+/;
    let category = name.replace("images/", "").replace(fileExtReg, "");
    let capList: string[] = [];
    const catSplit = category.split("_");
    catSplit.forEach(function (word) {
      const w: string = word.charAt(0).toUpperCase().concat(word.slice(1));
      capList.push(w);
    });
    let capitalWordSpaced: string = "";
    capList.forEach(() => (capitalWordSpaced = capList.join(" ")));

    // Table value setup
    const capitalWordWithUnderscores = capitalWordSpaced.replace(" ", "_");
    category = capitalWordSpaced;
    const route = capitalWordWithUnderscores;

    try {
      // Begin SQL Transaction
      await pgClient.query("BEGIN");
      // Check if schema and table exist before querying
      const schemaTableCheck = await pgClient.query(
        format(
          "select 1 FROM INFORMATION_SCHEMA.tables where table_schema = $1 and table_name = $2",
        ),
        ["projects", "categories"],
      );
      if (schemaTableCheck.rowCount === 0) {
        console.log("Schema projects.categories has not been created yet!");
        await pgClient.query("ROLLBACK");
      }

      // Query to get list of categories
      const categories = await pgClient.query(
        `select category from projects.categories`,
      );
      // Name of schema and table to check for and create in db
      const schemaName = "projects";
      const tableName = "categories";

      // Check if category is in projects.categories
      const categoryCheck = categories.rows.some(
        (row) => row.category === category,
      );

      // If schema not in db then insert row in project categories table, create schema, and corresponding table
      if (!categoryCheck) {
        // Insert row into projects.categories
        const insertQuery = format(
          `INSERT INTO %I.%I ( category, description, image, route) VALUES ( $1, $2, $3, $4) `,
          schemaName,
          tableName,
        );
        await pgClient.query(insertQuery, [
          category,
          "DESCRIPTION",
          obj.name,
          route,
        ]);
        const newCategoryCheck = await pgClient.query(
          `select category from projects.categories where category = '${category}'`,
        );
        if (newCategoryCheck.rowCount === 1) {
          console.log(`Inserted Successfully for ${category}`);
          logger.info(`Inserted Successfully for ${category}`);
        } else {
          console.log(`Error Inserting Row for ${category}`);
          logger.error(`Error Inserting Row for ${category}`);
        }
        // End SQL Transaction
      }
      await pgClient.query("COMMIT");
    } catch (e) {
      await pgClient.query("ROLLBACK");
      console.log("Transaction Failed and Rolled Back: ", e);
    }
  });
};

// Get Project Posts
export const getProjectsCategoryAssets = async (req, res) => {
  // *ModelName*.find({}) returns all objects in the collection
  // const categories = await ProjectCategories.find({});
  try {
    let query = await pgClient.query(`select * from projects.categories`);
    const categories = query.rows;
    console.log(categories);
    if (!categories) {
      return res.status(404).json("No categories found");
    }
    return res.status(200).json(categories);
  } catch (e) {
    console.log("Error: ", e);
    return res.status(500).json({ error: e });
  }
};

export const getProjectPosts = async function (req, res) {
  const projectCategory = req.params.category.replaceAll("_", " ");
  try {
    // const projectCategory = req.headers.category;
    const schemaName = "projects";
    const tableName = "posts";
    console.log(`Project Category: ${projectCategory}`);
    if (!projectCategory) {
      return res.status(404).json("No category sent in header");
    }

    try {
      await pgClient.query("BEGIN");

      const posts = await pgClient.query(
        format(
          `SELECT username, title, category, description, acceptance_criteria, is_public, is_group, teammates, etc, roles_needed, timestamp, to_char(timestamp,'FMMonth, DD FMHH12:MI AM') as display_timestamp, images FROM %I.%I WHERE category = '${projectCategory}' AND timestamp < now() AND is_public = true ORDER BY timestamp DESC LIMIT 20`,

          schemaName,
          tableName,
        ),
      );
      await pgClient.query("COMMIT");
      return res.status(200).json(posts.rows);
    } catch (e) {
      console.log("Unable to read from DB. Rolling Back...");
      logger.error(
        `There was an error retrieving posts for ${projectCategory}: ${e}`,
      );
      await pgClient.query("ROLLBACK");
      return res
        .status(400)
        .json(`There was an error retrieving posts for ${projectCategory}`);
    }
  } catch (e) {
    console.log("Error: ", e);
    logger.error(
      `There was an error retrieving posts for ${projectCategory}: ${e}`,
    );
    return res
      .status(500)
      .json(`There was an error retrieving posts for ${projectCategory}`);
  }
};

// Create New Project Post
export const createNewProject = async (req, res) => {
  let category = req.body.category;
  if (!category) {
    return res.status(400).json("Invalid project");
  }

  let body = req.body;
  const schemaName = "projects";
  const tableName = "posts";
  const columns = Object.keys(body);
  let values: string[] = [];
  let valuesPlaceholders: string[] = [];
  for (let i = 1; i < Object.keys(body).length + 1; i++) {
    valuesPlaceholders.push(`$${i}`);
  }
  console.log(valuesPlaceholders);

  // Check if Default Image is Needed
  if (!body.images || (Array.isArray(body.images) && body.images.length < 1)) {
    console.log("No Images List Sent");
    for (const cat in categoriesJson) {
      if (body.category == cat) {
        body.images = [categoriesJson[cat]];
      }
    }
  }

  if (
    !body.teammates ||
    (Array.isArray(body.teammates) && body.teammates.length < 1)
  ) {
    console.log("No Teammates List Sent");
  }

  if (
    !body.roles_needed ||
    (Array.isArray(body.roles_needed) && body.roles_needed.length < 1)
  ) {
    console.log("No Roles Needed List Sent");
  }
  values = Object.values(body);
  console.log("Values After Images Check: ", values);

  try {
    const insertQuery = format(
      `INSERT INTO %I.%I (${columns}) VALUES (${valuesPlaceholders})`,
      schemaName,
      tableName,
    );
    // console.log("Insert Query: ", insertQuery);
    await pgClient.query("BEGIN");
    await pgClient.query(insertQuery, values);
    await pgClient.query("COMMIT");
    console.log(`Project ${req.body.title} Posted Successfully`);
  } catch (e) {
    await pgClient.query("ROLLBACK");
    console.log("Could not insert into table: ", e);
    return res.status(400).json("Could not insert into database");
  }

  return res.status(201).json({
    message: `Project ${req.body.title} Posted Successfully`,
    error: "",
  });
};

// Get Project IDs for User
export const getProjectIds = async (req, res) => {
  const username: string = req.query.username;
  console.log(`Getting PIDs for Username: ${username}`);

  if (!username) return res.status(404).json("No Username Found");

  try {
    await pgClient.query("BEGIN");
    const pidQuery =
      "select id from projects.posts where $1 = ANY(teammates) or username = $1";
    const pidsResult = await pgClient.query(pidQuery, [username]);
    const pidsRows: any[] = pidsResult.rows;
    const pids = pidsRows.map((pid) => pid.id);
    await pgClient.query("COMMIT");

    return res.status(200).json({ pids: pids });
  } catch (e) {
    await pgClient.query("ROLLBACK");
    logger.error(`Unable to query for user's PIDs: ${e}`);
    return res.status(500).json({ error: `Unable to Get Project PID: ${e}` });
  }
};

export const getProjectData = async (req, res) => {
  // PIDs are stored as BIGINTs
  // console.log(`getProjectData Request Body: ${req.body}`);
  const errorRes: ProjectRes = {
    res: "Malformed Request",
    success: false,
    error: "No PID Found in Request Body",
  };

  let pids: any[] = req.body.pids;

  if (!pids || !Array.isArray(pids)) {
    return res.status(400).json(errorRes);
  }

  pids = pids.map((pid) => Number(pid));

  if (pids.some((pid) => !Number.isInteger(pid))) {
    return res.status(400).json(errorRes);
  }

  try {
    await pgClient.query("BEGIN");
    const projectQuery = await pgClient.query(
      "select id, username, title, category, description, is_public, is_group, teammates, etc, roles_needed, timestamp, images from projects.posts where id = ANY($1::BIGINT[]) ORDER BY timestamp ASC",
      [pids],
    );
    const projectsData = projectQuery.rows;
    const response: ProjectRes = {
      res: projectsData,
      success: true,
      error: "",
    };
    return res.status(200).json(response);
  } catch (e) {
    console.log("Unable to Query Project Data by PIDs");
    await pgClient.query("ROLLBACK");
    const response: ProjectRes = {
      res: null,
      success: false,
      error: `Unable to Query Project Data by PIDs: ${e}`,
    };
    return res.status(500).json(response);
  }
};
// Join Room for Project Feed by PID
export const joinProjectRoom = (socket) => {
  socket.on("joinProjectRoom", (pid, username) => {
    socket.data.username = username;
    const room = `PID: ${pid.toString()}`;
    socket.join(room);
    console.log(`Socket ${socket.id} Joined Room ${room} Successfully`);
    // console.log(`Socket Data: ${Object.entries(socket.data)}`);
    io.to(pid).emit("roomJoined", { pid, username });
  });
};

// Create Project Feed Post Based on PID
export const createProjectFeedPost = async (socket) => {
  socket.on("createProjectFeedPost", async (reqBody, ack) => {
    console.log("Creating Post for Socket ID: ", socket.id);
    const username = reqBody["username"];
    const pid = reqBody["pid"];
    const content = reqBody["content"];
    const event_type = reqBody["event_type"];

    try {
      await pgClient.query("BEGIN");
      // Insert New Post and Return It to Update Feed on Front End
      let newPost = await pgClient.query(
        format(
          `INSERT INTO %I.%I (pid, username, event_type, content) VALUES ($1, $2, $3, $4) RETURNING pid, username, timestamp, to_char(timestamp, 'FMMonth, DD FMHH12:MI AM') as display_timestamp, content`,
          "projects",
          "feeds",
        ),
        [pid, username, event_type, content],
      );
      newPost = newPost.rows[0];
      // console.log("Feed: ", newPost);

      await pgClient.query("COMMIT");

      // console.log(`Emitting feedUpdate to Room: ${pid}...`);
      ack();
      // Emit to Specific Room
      io.to(`PID: ${pid.toString()}`).emit("feedUpdate", newPost);
    } catch (e) {
      await pgClient.query("ROLLBACK");
      logger.error(`Error Creating New Project Feed Post: ${e}`);
      console.log(`Error Creating New Project Feed Post: ${e}`);
    }
  });
};

// Retrieve Project Feed by PID
export const getProjectFeed = (socket) => {
  socket.on("getProjectFeed", async (pid) => {
    // Join Room for PID

    // console.log("Socket ID for getProjectFeed: ", socket.id, pid);
    console.log(`Retrieving Project Feed for PID: ${pid}`);
    // Query DB for Posts Based on PID
    try {
      await pgClient.query("BEGIN");
      const feed = await pgClient.query(
        format(
          `SELECT id, pid, username, timestamp, to_char(timestamp,'FMMonth, DD FMHH12:MI AM') as display_timestamp, content from %I.%I where pid = $1 ORDER BY timestamp DESC LIMIT 20`,
          "projects",
          "feeds",
        ),
        [pid],
      );
      // console.log("Feed: ", feed.rows);

      await pgClient.query("COMMIT");
      // console.log(`Feed Rows: ${feed.rows}`);
      socket.emit("feedResponse", feed.rows);
    } catch (e) {
      await pgClient.query("ROLLBACK");
      logger.error(`Error Querying for Project Feed: ${e}`);
      console.log(`Error Querying for Project Feed: ${e}`);
    }
  });
};

export const onlineTeammates = (socket) => {
  socket.on("getProjectTeammates", async (pid) => {
    const room = `PID: ${pid}`;
    console.log(`Socket PID: ${pid}`);
    const sockets = await io.in(room).fetchSockets();
    // console.log(sockets.map((s) => ({ id: s.id, username: s.data?.username })));
    const teammates = [
      ...new Set(
        sockets.map((sock) => ({ pid: pid, username: sock.data?.username })),
      ),
    ];
    console.log(`Teammates: ${JSON.stringify(teammates)}`);
    console.log(typeof pid, JSON.stringify(pid));
    io.to(room).emit("teammatesOnProject", teammates);
  });
};
