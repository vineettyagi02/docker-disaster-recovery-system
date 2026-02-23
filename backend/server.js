const express = require("express");
const { Client } = require("pg");

const app = express();

const client = new Client({
  host: "db",
  user: "postgres",
  password: "postgres",
  database: "appdb"
});

client.connect()
  .then(() => console.log("Connected to DB"))
  .catch(err => console.error("DB Connection Error:", err));

app.get("/health", (req, res) => {
  res.send("Backend OK");
});

app.listen(5000, () => {
  console.log("Server running on port 5000");
});
