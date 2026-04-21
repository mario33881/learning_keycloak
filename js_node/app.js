import express from 'express';
import Keycloak from 'keycloak-connect';
import session from 'express-session';

const app = express();
const port = 3000;

const memoryStore = new session.MemoryStore();
app.use(session({
  secret: 'some_long_random_string',
  resave: false,
  saveUninitialized: true,
  store: memoryStore
}));

// Middleware configuration loaded from keycloak.json file.
const keycloak = new Keycloak({ store: memoryStore });

app.use(keycloak.middleware());

app.get('/public', (req, res) => {
    res.json({message: 'public'});
});

app.get('/secured', keycloak.protect(), (req, res) => {
    res.set('Content-Type', 'text/html');
    res.send(Buffer.from('<h2>Secured</h2>'));
});

app.get('/protected', keycloak.protect('protected'), (req, res) => {
    res.set('Content-Type', 'text/html');
    res.send(Buffer.from('<h2>Protected</h2>'));
});

app.get('/admin', keycloak.protect('js_node:admin'), (req, res) => {
    res.json({message: 'admin'});
});

app.use('/{*any}', (req, res) => {
    res.send('Not found!');
});

app.listen(port, () => {
    console.log(`Listening on port ${port}.`);
});
