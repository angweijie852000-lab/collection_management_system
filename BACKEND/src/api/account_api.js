const API_URL = import.meta.env.VITE_API_URL;


export async function login() {
    //taken from original authService



}

export  async function register(email, password) {
    const response = await fetch(`${API_URL}/api/auth/register`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ email, password })
    });

    const result = await response.json();

    if (!response.ok) {
        throw new Error(result.message);
    }

    return result;
}


export async function deleteAccount(){


    
}