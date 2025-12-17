import os
from dotenv import load_dotenv
import sqlite3

load_dotenv()

# Determine database type from URL
DATABASE_URL = os.getenv('DATABASE_URL', 'sqlite:///campus_scheduler.db')
IS_SQLITE = DATABASE_URL.startswith('sqlite://')

if not IS_SQLITE:
    import psycopg2
    from psycopg2.extras import RealDictCursor
    from psycopg2.pool import SimpleConnectionPool

class Database:
    _pool = None
    
    @classmethod
    def initialize(cls):
        """Initialize database connection pool"""
        if cls._pool is None:
            try:
                if IS_SQLITE:
                    # SQLite connection
                    db_path = DATABASE_URL.replace('sqlite:///', '')
                    sqlite3.register_adapter(bool, int)
                    sqlite3.register_converter("BOOLEAN", lambda x: bool(int(x)))
                    cls._pool = sqlite3.connect(db_path, check_same_thread=False)
                    cls._pool.row_factory = sqlite3.Row
                    print("✅ SQLite database initialized")
                else:
                    # PostgreSQL connection pool
                    cls._pool = SimpleConnectionPool(
                        1, 20,
                        DATABASE_URL
                    )
                    print("✅ PostgreSQL connection pool initialized")
            except Exception as e:
                print(f"❌ Database initialization error: {e}")
                raise
    
    @classmethod
    def get_connection(cls):
        """Get a connection from the pool"""
        if cls._pool is None:
            cls.initialize()
        return cls._pool
    
    @classmethod
    def return_connection(cls, conn):
        """Return a connection to the pool (no-op for SQLite)"""
        pass
    
    @classmethod
    def close_all_connections(cls):
        """Close all connections in the pool"""
        if cls._pool:
            if IS_SQLITE:
                cls._pool.close()
            else:
                cls._pool.closeall()
            print("✅ All database connections closed")

def get_db():
    """Context manager for database connections"""
    conn = Database.get_connection()
    try:
        yield conn
    finally:
        Database.return_connection(conn)

def execute_query(query, params=None, fetch=True):
    """Execute a query and return results"""
    conn = Database.get_connection()
    try:
        if IS_SQLITE:
            cursor = conn.cursor()
            # Replace %s with ? for SQLite
            sqlite_query = query.replace('%s', '?')
            cursor.execute(sqlite_query, params or [])
            if fetch:
                result = cursor.fetchall()
                # Convert sqlite3.Row objects to dicts
                return [dict(row) for row in result] if result else []
            else:
                conn.commit()
                return cursor.rowcount
        else:
            with conn.cursor() as cursor:
                cursor.execute(query, params)
                if fetch:
                    result = cursor.fetchall()
                    return result
                else:
                    conn.commit()
                    return cursor.rowcount
    except Exception as e:
        if not IS_SQLITE:
            conn.rollback()
        print(f"Query execution error: {e}")
        print(f"Query: {query}")
        print(f"Params: {params}")
        raise
    finally:
        Database.return_connection(conn)

def execute_many(query, params_list):
    """Execute multiple queries in a transaction"""
    conn = Database.get_connection()
    try:
        if IS_SQLITE:
            cursor = conn.cursor()
            cursor.executemany(query, params_list)
            conn.commit()
            return cursor.rowcount
        else:
            with conn.cursor() as cursor:
                cursor.executemany(query, params_list)
                conn.commit()
                return cursor.rowcount
    except Exception as e:
        if not IS_SQLITE:
            conn.rollback()
        print(f"Batch execution error: {e}")
        raise
    finally:
        Database.return_connection(conn)

def init_db():
    """Initialize database with schema"""
    conn = Database.get_connection()
    try:
        with open('db/schema.sql', 'r') as f:
            schema = f.read()
        
        if IS_SQLITE:
            cursor = conn.cursor()
            cursor.executescript(schema)
            conn.commit()
            cursor.close()
        else:
            with conn.cursor() as cursor:
                cursor.execute(schema)
                conn.commit()
        print("✅ Database schema initialized successfully")
    except Exception as e:
        if not IS_SQLITE:
            conn.rollback()
        print(f"❌ Schema initialization error: {e}")
        raise
    finally:
        Database.return_connection(conn)