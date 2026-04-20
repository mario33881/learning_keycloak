import Keycloak from 'keycloak-js';

const keycloak = new Keycloak({
    url: "http://localhost:8080",
    realm: "myrealm",
    clientId: "js_spa"
});

const logOutButton = document.getElementById("logout");
const nameContainer = document.getElementById("name");
const loggedInSpan = document.getElementById("is-logged-in");

logOutButton.addEventListener("click", async() => {
    console.log("logging out...");
    await keycloak.logout();
});

try {
    const authenticated = await keycloak.init({onLoad: 'login-required'});
    console.log(authenticated);
    if (authenticated) {
        console.log('User is authenticated');
        loggedInSpan.textContent = "logged in";
        nameContainer.textContent = `Welcome ${keycloak.idTokenParsed.name}`;
        console.log("keycloak object:", keycloak);
    } else {
        console.log('User is not authenticated');
    }
} catch (error) {
    console.error('Failed to initialize adapter:', error);
}
