from pydantic import BaseModel
from typing import Optional, List, Dict, Any
from datetime import datetime

class QueryRequest(BaseModel):
    query: str
    user_id: Optional[str] = None
    include_mydata: bool = False

class QueryResponse(BaseModel):
    result: str
    personalized: bool = False
    data_used: Optional[List[str]] = None

class MyDataConnection(BaseModel):
    id: str
    user_id: str
    bank_name: str
    account_type: str
    status: str = "connected"
    balance: Optional[float] = None
    transaction_history: Optional[List[Dict[str, Any]]] = None
    connected_at: datetime
    last_sync: Optional[datetime] = None

class UserProfile(BaseModel):
    user_id: str
    name: Optional[str] = None
    age: Optional[int] = None
    income_level: Optional[str] = None
    risk_tolerance: Optional[str] = None
    financial_goals: Optional[List[str]] = None
    mydata_connections: Optional[List[MyDataConnection]] = None
    created_at: datetime
    updated_at: datetime

class MyDataSyncRequest(BaseModel):
    user_id: str
    bank_name: str
    account_type: str

class MyDataSyncResponse(BaseModel):
    success: bool
    message: str
    data: Optional[Dict[str, Any]] = None