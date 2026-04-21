#import "@preview/colorful-boxes:1.4.3": colorbox

#set text(
  font: "New Computer Modern",
  size: 14pt
)

#set par(
  justify: true,
  leading: 0.52em,
)

#set heading(numbering: "1.")
#set page(numbering: "1")

#align(center)[
  #title[
    LEARNING KEYCLOAK
  ]

  #set text(16pt)
  Stefano Zenaro
]


= Authentication

Authenticating a user means to verify the identity of the user.

== Simple Login

In traditional applications, the user types the username and password in a form and sends it to the backend.

The backend performs hashing operations and checks if there's a match between the data stored in a database with the form data.

A session cookie is then used to keep the user logged in and authenticated.

Implementing and maintaining the authentication code in a secure way is not easy.

OAuth 2.0 and OpenID Connect are standards which allow to avoid having to implement authentication from scratch.

== Single Sign-On

In a Single Sign-On system, a user can authenticate once using an account and then they get access to different applications and systems without having to log into each one.

Older applications use SAML, while newer ones use OAuth and OpenID Connect.
They can also be used together.

== Mobile App Login

Users of native mobile applications can also use OAuth and OpenID Connect to authenticate themselves.

== Delegated Authorization with OAuth

OAuth allows for an application to get the authorization to access data without giving the credentials directly to it.

This is useful to grant access to an API or to user data from authorized systems.

OAuth alone is not intended to be used for authentication.

=== OAuth Terminology

- Resource Owner: the user which wants to log in and owns the data.
- Client: the application that wants to access the data.
- Authorization server: it is the service that allows the user to log in and to give permissions to the client to access the data.
- Resource server: API/system that allows to access the user's data once the client is authorized.
- Authorization grant: proves that the user logged in, after consenting that they want to give permissions to the client.
- Callback/Redirect URI: where the authorization server redirects the user back to the client application.
- Access token: used by the client to access the data on the resource server.
- Scope: a scope is a permission type.

  The authorization server has a list of scopes, such as `service.access`, `service.read`, `service.write`, `service.delete`, ....

  The client can ask for one or multiple scopes.

- Consent: the authorization server shows to the user the list of permissions that will be given to the client/application if they consent.

- Back channel: highly secure communication channel. For example, communications between backend services.
- Front channel: less secure communication channel. For example, communications with the frontend browser.

=== OAuth Authorization Flow

1. The resource owner (the user of your client/application) clicks on `Login with <service>`.

  ```
  .../auth?
    client_id=<client ID>&
    redirect_uri=<redirect URI>&
    scope=<scopes>&
    response_type=code
  ```

2. The user is redirected to the authorization server to login.

  The request specifies the client/application ID, a redirect URI and the response type, which is the desired authorization grant (such as the authorization `code` flow).

  The redirect URI is used at the end of the process to bring the user back to the application.

  The request also specifies the permissions (scopes) that the application requires.

  Other state data can be specified if desired.

3. The user logs in, giving the credentials to the authorization server.
4. The user consents or denies access to the information required by the client/application.
5. The user is redirected to the callback/redirect URI of the application.

  If the authentication uses the authorization code flow, the redirect contains the authorization code (and the specified state information).

  If the authentication fails, the callback receives an error and a description message.

6. The application can then interact with the authorization server to exchange the authorization code for an access token (with a POST request).

  The request contains the authorization code, the client id, client secret and grant type.

  ```
  POST ...
  Content-Type: application/x-www-form-urlencoded

  code=<authorization code>&
  client_id=<client ID>&
  client_secret=<client secret>&
  grant_type=authorization_code
  ```

  If the authorization code is still valid, the application receives the access token,
  which is scoped to the permissions that where initially requested.

  While the interactions with the browser are done in the front channel,
  this exchange is done in the back channel: this prevents intercepted
  requests, for example, to be used to exchange the code for the token.
  A secret key can be added to the request to make the exchange possible only between the application and the authorization server.

  The token data contains the access token, an expiry time and a "Bearer" token type.

  ```
  {
    "acess_token": "<token>",
    "expires_in": <time>,
    "token_type": "Bearer"
  }
  ```

7. The application uses the access token to access the data using the resource server.

  ```
  GET ...
  Authorization: Bearer <token>
  ```

  The resource server should only allow to perform the operations that were allowed by the user after logging in with the authorization server.
  The token must also be validated before doing anything else.

  This communication is also done in the back channel.

=== Setting Up OAuth

The developer of the application must register the application to the authorization server by creating a "client".

The developer then receives the Client ID and a client secret, which are used to identify the application to the authorization server.

The Client ID is not sensitive information and is used when the first request of the OAuth flow starts.

The Client Secret is sensitive information and is only used in the back channel by the application to communicate with the authorization server to exchange the authorization code with the access token.

=== OAuth Grant Types

OAuth supports many different grant types or flows:

- Authorization code flow: uses both the front channel and the back channel for security reasons.

  This should be used for web applications that have a server backend.

  Native mobile apps should use this flow with the addition of PKCE.

- Implicit flow: uses only the front channel. Useful for apps which don't have a backend, such as Single Page Application  written in JavaScript.

  In this case, the response type is "token" (instead of "code") and there's no authorization code to exchange.

  This is less secure, because the token is directly exposed to the browser.
  The application must store and handle the token correctly.

- Resource owner password credentials flow: uses only the back channel. Useful for older applications.

  It shouldn't be used for new applications.

- Client credentials flow: uses only the back channel.

  Tipically used for machine to machine or microservices communication.

=== OAuth For Authentication: OpenID Connect

OAuth wasn't intended to be used for authentication: it was designed for authorization.

For example, OAuth doesn't have a standard way for obtaining user information.

OpenID Connect is a standard implementation for authentication built on top of OAuth.

It adds:

- An ID token, which identifies the user and can contain additional data (such as the email address). It is encoded as a JSON Web Token (JWT).
- A UserInfo endpoint to get more information about the user if the data stored in the token is insufficient.
- A standard set of scopes, such as the `openid` scope.

During the initial request, the client asks to the authorization server for the `openid` scope. The response type can be `code` (preferred), (access) `token` or `id_token`.

With response type `code`, the application receives an authorization code which can be exchanged for two tokens: the access token and the ID token.

If the application is a web application, the browser can store the tokens in a session cookie. If the application is a native mobile app, they can be stored in secure storage.

The ID token can be used by the application to display some information, like the username of the logged in user.

=== JSON Web Token

JSON Web Tokens are a way of encoding data.

It is composed of three portions separated by dots:

- header
- payload/claims: used by the application to show user information, when the token expires, ...
- signature: used to verify that the ID token hasn't been modified

= Keycloak

Keycloak is an open source solution for Identity and Access Management.

It allows users to authenticate to multiple applications at once using Single Sign On.

== Realms

Realms allow to handle groups of applications and users separately.

Create a realm by accessing the admin console:

1. Click on "manage realms"
2. Click on "create realm"
3. enter a realm name
.4 click create

From the "Manage realms" section, you can change the current realm.

== Users

A user is a set of credentials and other details which are used to authenticate using Keycloak.

To create a new user:

1. Select in "Manage realms" the realm where the user can authenticate to.
2. Select "Users"
3. Select "Create new user"
4. Add the general information
5. Click on "Create"
6. In the "Credentials" section, click "set password"
7. Enter the password twice and click "save"
8. Confirm

== Clients

A client is an application which interacts with keycloak to authenticate a user.

1. Select in "Manage realms" the realm where the application will be registered in.
2. Select "Clients"
3. Click "Create client"
4. To use OAuth and OpenID Connect, set the client type to "OpenID Connect"
5. Specify the Client ID, which is the application identifier
6. Click "Next"
7. Choose the desired authentication flow:

  - standard flow is OAuth's authorization code flow
  - implicit flow is OAuth's implicit flow
  - direct access grants is OAuth's resource owner password credentials grant
  - service account roles is OAuth's client credentials grant

8. Click "next"
9. Specify the redirect URIs
10. Specify the CORS web origins
11. Click "save"

== Roles

Roles can be given to a user to determine the kinds of authorization permissions they have.

There are two types of roles:

- Realm roles: they apply to all clients/applications in the realm
- Client roles: they apply to one client/application

=== Realm Roles

Realm roles are user authorization permissions valid at realm level.

To create a realm role:

1. Select in "Manage realms" the realm
2. Select "Realm roles"
3. Click "Create Role"
4. Enter a name
5. Click "Save"

To assign a realm role to a user:

1. Open the "Users" configuration of the current realm
2. Select a user
3. Go to the "Role mapping" section of the user
4. Select "Assign role", "Realm roles"
5. Tick the checkbox with the role to assign to the user
5. Click "Assign"

=== Client Roles

Client roles are user authorization permissions valid at client/application level.

To create a client role:

1. Select in "Manage realms" the realm
2. Select "Clients"
3. Select the client which will contain the new role
3. Go to the "Roles" section
4. Click "Create role"
5. Enter a name
6. Click "Save"

To assign a client role to a user:

1. Open the "Users" configuration of the current realm
2. Select a user
3. Go to the "Role mapping" section of the user
4. Select "Assign role", "Client roles"
5. Tick the checkbox with the role to assign to the user
5. Click "Assign"

== Securing a SPA application

To secure a Single Page Application:

1. Create a client on keycloak
2. Use the Keycloak JavaScript adapter (`keycloak-js` library) to interact with keycloak.

#colorbox([You can read more at https://www.keycloak.org/securing-apps/javascript-adapter], title: "Note")

== Securing a Node.Js application

To secure a Node.js backend:

1. Create a client on keycloak
2. Use the NodeJS adapter (`keycloak-connect` library) to interact with keycloak.

#colorbox([You can read more at https://www.keycloak.org/securing-apps/nodejs-adapter], title: "Note")
