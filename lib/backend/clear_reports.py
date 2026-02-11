import pymongo

# 🔹 Connect to MongoDB
client = pymongo.MongoClient(
    "mongodb+srv://arunm24703_db_user:enMS56i8tuuYvQqU@cluster0.zbwu8nj.mongodb.net/civeye?retryWrites=true&w=majority"
)
db = client.civeye
reports_collection = db.reports

# 🔹 Delete all documents in the collection
result = reports_collection.delete_many({})  # empty filter = delete all
print(f"✅ Deleted {result.deleted_count} documents from 'reports' collection")
