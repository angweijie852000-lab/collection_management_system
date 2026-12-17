import {  Routes, Route } from 'react-router-dom';

import LandingPage from './pages/LandingPage';

  import LoginPage from './pages/LoginPage';
import RegisterPage from './pages/RegisterPage';
import DashboardPage from './pages/DashboardPage';
import CollectionPage from './pages/CollectionPage';
import AddItemPage from './pages/AddItemPage';
import EditItemPage from './pages/EditItemPage';
import CollectionSettingsPage from './pages/CollectionSettingsPage';



function App() {
    return (<>

    
       <Routes>

               
                <Route path="/" element={<LandingPage />} />
                 <Route path="/login" element={<LoginPage />} />
              
                  <Route path="/register" element={<RegisterPage />} />
         
            </Routes>
          
    </>
   
           
     
    );
}

export default App;