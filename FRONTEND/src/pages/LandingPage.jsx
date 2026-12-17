import { Link } from 'react-router-dom';
import LoginPage from './LoginPage';

function LandingPage() {
    return (
        <div>
            <h1>Universal Collection Management System</h1>
            <h1>I AM LANDING PAGE</h1>

{/**
 *   <Link to="/login">
                Login
            </Link>
            <br></br>
 */}
          

          <LoginPage/> {/**login part on splash page, register can be the other page */}
{/**
 * 
            <Link to="/register">
                Create Account
            </Link>
 */}
        </div>
    );
}

export default LandingPage;