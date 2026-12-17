import { useState } from 'react';
import { Link } from 'react-router-dom';
import FormInput from '../assets/FormInput';
import HomeButton from '../assets/HomeButton';
const API_BASE = `${import.meta.env.VITE_API_BASE_URL}/api`; //take from frontend env, link to backend

function LoginPage() {

    const [formData, setFormData] = useState({
        email: '',
        password: ''
    });

    function handleChange(e) {
        const { name, value } = e.target;

        setFormData(prev => ({
            ...prev,
            [name]: value
        }));
    }

        //change this so that it goes to api instead
   async  function handleSubmit(e) {
        e.preventDefault();

        console.log(formData);

        // Supabase login will be implemented here.
         try {
        const data = await authService.login(
            formData.email,
            formData.password
        );

        console.log('Login successful:', data.user);

    } catch (error) {
        console.error('Login failed:', error.message);
    }
    }

    return (
        <div style={{ border: "1px solid black" }}>
            {/**theres a quick box on this object */}
            {/**        <HomeButton/>*/}
            <h1>Login</h1>

            <form onSubmit={handleSubmit}>

                <FormInput
                    label="Email"
                    type="email"
                    name="email"
                    value={formData.email}
                    onChange={handleChange}
                    placeholder="Enter your email"
                />

                <FormInput
                    label="Password"
                    type="password"
                    name="password"
                    value={formData.password}
                    onChange={handleChange}
                    placeholder="Enter your password"
                />

                <button type="submit">
                    Login
                </button>

            </form>

            <p>
                Don't have an account?{' '}
                <Link to="/register">
                    Create Account
                </Link>
            </p>
        </div>
    );
}

export default LoginPage;