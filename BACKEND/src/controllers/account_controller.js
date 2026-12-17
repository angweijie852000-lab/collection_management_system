//const pool = require('../config/supabaseDb');
//const bcrypt = require('bcryptjs');
//const jwt = require('jsonwebtoken');


exports.register = async (req, res) => {
    console.log(`reached register controller`);




  
};

const supabase = require('../config/supabase');

const accountController = {

    async register(req, res) {

        try {
            // 1. Receive data from frontend
            const { email, password } = req.body;

            // 2. Basic validation
            if (!email || !password) {
                return res.status(400).json({
                    message: 'Email and password are required.'
                });
            }

            // 3. Register user through Supabase Auth
            const { data, error } = await supabase.auth.signUp({
                email: email.trim(),
                password: password
            });

            // 4. Handle Supabase error
            if (error) {
                return res.status(400).json({
                    message: error.message
                });
            }

            // 5. Send result back to frontend
            return res.status(201).json({
                message: data.session
                    ? 'Registration successful.'
                    : 'Registration successful. Please check your email to verify your account.',
                user: data.user,
                session: data.session
            });

        } catch (error) {
            console.error('Registration error:', error);

            return res.status(500).json({
                message: 'An unexpected server error occurred.'
            });
        }
    }

};

module.exports = accountController;