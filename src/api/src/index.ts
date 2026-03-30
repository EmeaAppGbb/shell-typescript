import app from "./app.js";

const port = parseInt(process.env["PORT"] ?? "5001", 10);

app.listen(port, () => {
  console.log(`API listening on port ${port}`);
});
