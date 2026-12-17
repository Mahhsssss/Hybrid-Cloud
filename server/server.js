const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = 3000;
const PUBLIC = path.join(__dirname, '..', 'public');

const server = http.createServer((req, res) => {
  // The "are you open?" sign
  if (req.url === '/api/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: 'ok', time: new Date().toISOString() }));
    return;
  }

if (req.url === '/api/pipeline') {
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({
    stages: ['Build', 'Test', 'Deploy'],
    status: 'idle',
    updated: new Date().toISOString()
  }));
  return;
}


  // Serve the website
  let file = req.url === '/' ? '/index.html' : req.url;
  fs.readFile(path.join(PUBLIC, file), (err, data) => {
    if (err) {
      res.writeHead(404, { 'Content-Type': 'text/plain' });
      res.end('Not found');
      return;
    }
    res.writeHead(200, { 'Content-Type': 'text/html' });
    res.end(data);
  });
});

server.listen(PORT, () => console.log('App running on port ' + PORT));

