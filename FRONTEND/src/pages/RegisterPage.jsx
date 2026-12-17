
import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import HomeButton from '../assets/HomeButton';
import FormInput from '../assets/FormInput';
//import authService from '../../../BACKEND/src/services/authService';
import { register } from '../../../BACKEND/src/api/account_api';
const API_BASE = `${import.meta.env.VITE_API_BASE_URL}/api`; //take from frontend env, link to backend

function RegisterPage() {

    const navigate = useNavigate();

    const [formData, setFormData] = useState({
        email: '',
        password: '',
        confirmPassword: ''
    });

    const [error, setError] = useState('');
    const [loading, setLoading] = useState(false);

    function handleChange(e) {
        const { name, value } = e.target;

        setFormData(prev => ({
            ...prev,
            [name]: value
        }));
    }

    //change this so that it goes to api instead
    async function handleSubmit(e) {
        e.preventDefault();

        setError('');

        if (formData.password !== formData.confirmPassword) {
            setError('Passwords do not match.');
            return;
        }

        setLoading(true);

        try {
            await register(
                formData.email,
                formData.password
            );

            navigate('/login');

        } catch (err) {
            setError(err.message);

        } finally {
            setLoading(false);
        }
    }

    return (
        <div> 
             <HomeButton/>
            <h1>Create Account</h1>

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

                <FormInput
                    label="Confirm Password"
                    type="password"
                    name="confirmPassword"
                    value={formData.confirmPassword}
                    onChange={handleChange}
                    placeholder="Re-enter your password"
                />

                {error && (
                    <p style={{ color: 'red' }}>
                        {error}
                    </p>
                )}

                <button type="submit" disabled={loading}>
                    {loading ? 'Creating Account...' : 'Register'}
                </button>

            </form>

{/**
 *  <p>
                Already have an account?{' '}
                <Link to="/login">
                    Login
                </Link>
            </p>
 */}
           
        </div>
    );
}

export default RegisterPage;
