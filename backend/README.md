# SheGuard Backend

This is the Node.js backend for the SheGuard Women's Safety App.

## Setup

1.  Make sure you have Node.js installed.
2.  Open a terminal in this `backend` directory.
3.  Run `npm install` to install dependencies.

## Running the Server

Run the server with:

```bash
node server.js
```

The server will start on port 3000.

## API Endpoints

-   `POST /location`: specific log location.
-   `POST /api/sos`: Trigger SOS alert.
-   `GET /locations`: View location history.
-   `GET /api/sos_alerts`: View SOS history.

## Data Storage

Data is stored in `locations.txt` and `sos_alerts.txt` in JSON Lines format.
