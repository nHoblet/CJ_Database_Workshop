import os
from dotenv import load_dotenv
from fastapi import FastAPI, Depends, Header, HTTPException
from pydantic import BaseModel, Field
import psycopg
from psycopg.rows import dict_row
#Set up basic connectivity
app = FastAPI()

#Used when creating a psycopg connection to the PostgreSQL Database
def helper_get_config():
    """Read settings from the .env file / environment and return them as a dict."""
    load_dotenv()
    config = {
        "host": os.getenv("DB_HOST", "127.0.0.1"),
        "port": os.getenv("DB_PORT", "5432"),
        "dbname": os.getenv("DB_NAME"),
        "user": os.getenv("DB_USER"),
        "password": os.getenv("DB_PASSWORD"),
        "api_key": os.getenv("IMPERIAL_API_KEY"),
    }
    for name in ("dbname", "user", "password"):
        if not config[name]:
            raise RuntimeError(f"Missing setting for '{name}'. Check your .env file.")
    return config

#Used to create a new connection to PostgreSQL 
def helper_get_connection():
    """Open a new connection to PostgreSQL. Rows come back as dicts."""
    config = helper_get_config()
    return psycopg.connect(
        host=config["host"],
        port=config["port"],
        dbname=config["dbname"],
        user=config["user"],
        password=config["password"],
        row_factory=dict_row,
    )


#Reading data (Session 3 Helpers)

#Run a SQL Select on our database.
#The SQL, Params model is a counter to SQL injects
'''The 
    helper_run_select(
    "SELECT * FROM hunters WHERE planet = %s AND money > %s;",
    ("Tatooine", 5000),
)
prevents someone from running something like this: planet = "x'; DROP TABLE hunters; --"
In the future if we want to practice hacking a database like this we can change it back to just run the SQL.

'''

def helper_run_select(sql, params=()):
    with helper_get_connection as connection:
        cursor = connection.cursor()
        cursor.execute(sql, params)
        return cursor.fetchall()

#Used as opposed to run select when you want to pass just one planet instead of a list containing a single planet 
def helper_run_select_one(sql, params=()):
    """Run a SELECT and return the FIRST matching row as a dict, or None if there is none."""
    with helper_get_connection() as conn:
        cur = conn.cursor()
        cur.execute(sql, params)
        return cur.fetchone()

#Used when you want to throw an error when it fails to return the row you want
def helper_require_found(row, message):
    """Raise a 404 if row is None. Otherwise return the row unchanged."""
    if row is None:
        raise HTTPException(status_code=404, detail=message)
    return row

#Writing Information (Session 4 Helpers)

def helper_run_write(sql, params=()):
    """Run an INSERT / UPDATE / DELETE. Returns how many rows it changed (0 means nothing matched)."""
    with helper_get_connection() as conn:
        cur = conn.cursor()
        cur.execute(sql, params)
        return cur.rowcount


def helper_run_write_returning(sql, params=()):
    """Run an INSERT / UPDATE ... RETURNING ... and return the returned row as a dict (or None)."""
    with helper_get_connection() as conn:
        cur = conn.cursor()
        cur.execute(sql, params)
        return cur.fetchone()


def helper_verify_api_key(x_imperial_key: str = Header(None)):
    """Guard for write routes. Reads the 'x-imperial-key' header and compares it to IMPERIAL_API_KEY.
    Attach it to a route with: dependencies=[Depends(helper_verify_api_key)]"""
    api_key = helper_get_config()["api_key"]
    if not api_key or x_imperial_key != api_key:
        raise HTTPException(status_code=401, detail="Invalid or missing API key")

#Base Route 

@app.get("/ping")
def get_ping():
    """Health check: confirms the API server is reachable."""
    return {"message": "Connection successful! Linux server is awake."}


#Add After Here:
