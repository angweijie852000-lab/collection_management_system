
const express = require("express");
const cors = require("cors");

const app = express();

// Middleware
app.use(cors({
    origin: process.env.FRONTEND_URL || "http://localhost:5173"
}));

app.use(express.json());

// Test route
app.get("/", (req, res) => {
    res.status(200).json({
        message: "Collection Management System API is running."
    });
});

// Health check
app.get("/health", (req, res) => {
    res.status(200).json({
        status: "OK"
    });
});

module.exports = app;
