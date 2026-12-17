//actually runs

const express = require('express');
const cors = require('cors');
require("dotenv").config();

const app = express()
const PORT = process.env.PORT || 5000;




//i am backend server


// Middleware
app.use(cors({
    origin: [
        'http://localhost:5173',
        process.env.FRONTEND_URL
    ].filter(Boolean)
}));
app.use(express.json());



//import routes
const account_routes = require('./routes/account_routes');

//mount routes
app.use('/api/auth', account_routes);


console.log('URL loaded:', !!process.env.SUPABASE_URL);
console.log('KEY loaded:', !!process.env.SUPABASE_ANON_KEY);

//start server ========================================================
app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});