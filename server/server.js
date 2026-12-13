const jsonServer = require('json-server');
const express = require('express');

const server = jsonServer.create();
const router = jsonServer.router('db.json');
const middlewares = jsonServer.defaults();

server.use(middlewares);

server.use(express.json({ limit: '8mb' }));
server.use(express.urlencoded({ extended: true, limit: '8mb' }));

server.use(router);

server.listen(3000, '0.0.0.0', () => {
  console.log('ReWear AI JSON Server is running on port 3000');
});
