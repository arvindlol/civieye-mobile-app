import random
from datetime import datetime, timedelta
import pymongo

# 🔹 MongoDB Connection
client = pymongo.MongoClient(
    "mongodb+srv://arunm24703_db_user:enMS56i8tuuYvQqU@cluster0.zbwu8nj.mongodb.net/civeye?retryWrites=true&w=majority"
)
db = client.civeye
reports_collection = db.reports

# 🔹 BlueShield Categories
categories = [
    "cloudy water",
    "colored water",
    "dirty tank",
    "pipe leak",
    "broken toilets",
    "waste water",
    "broken waterpump"
]

# 🔹 Corresponding Image URLs
image_urls = [
    "https://firebasestorage.googleapis.com/v0/b/civeye-app.firebasestorage.app/o/reports%2Fcloudy%20water.jpg?alt=media&token=126c2efc-a490-4bf3-9ca7-884124854ebe",
    "https://firebasestorage.googleapis.com/v0/b/civeye-app.firebasestorage.app/o/reports%2Fcolored%20water.jpg?alt=media&token=da11b347-c22f-489b-8730-12ea229aa207",
    "https://firebasestorage.googleapis.com/v0/b/civeye-app.firebasestorage.app/o/reports%2Fdirty%20tank.jpeg?alt=media&token=e7390b88-5e2c-4578-9a44-004b25710261",
    "https://firebasestorage.googleapis.com/v0/b/civeye-app.firebasestorage.app/o/reports%2Fpipe%20leak.webp?alt=media&token=4049dc31-8488-4c16-b0a5-41e18fe68bf4",
    "https://firebasestorage.googleapis.com/v0/b/civeye-app.firebasestorage.app/o/reports%2Fbroken%20toilets.webp?alt=media&token=dd6649f9-740f-410b-9678-3ead9b1bd96e",
    "https://firebasestorage.googleapis.com/v0/b/civeye-app.firebasestorage.app/o/reports%2Fwaste%20water.jpeg?alt=media&token=33b0f571-175a-40a8-9e11-52034ed5ab45",
    "https://firebasestorage.googleapis.com/v0/b/civeye-app.firebasestorage.app/o/reports%2Fbroken%20waterpump.webp?alt=media&token=3c7f645a-ef85-4c55-9067-e1c76e73ec79"
]

# 🔹 Addresses (Urban + Rural mix)
addresses = [
    "Egmore, Chennai, Tamil Nadu 600008, India",
    "Adyar, Chennai, Tamil Nadu 600020, India",
    "Vellore, Tamil Nadu 632001, India",
    "Villupuram, Tamil Nadu 605602, India",
    "Tiruvannamalai, Tamil Nadu 606601, India",
    "Tambaram, Chennai, Tamil Nadu 600045, India",
    "Kanchipuram, Tamil Nadu 631501, India"
]

# 🔹 Status cycling
status_sequence = ["pending", "in-progress", "resolved"]
status_colors = {"pending": "#FF0000", "in-progress": "#FFFF00", "resolved": "#008000"}

# 🔹 Generate and insert 500 reports
for i in range(500):
    idx = i % len(categories)
    status_idx = i % 3
    status = status_sequence[status_idx]
    status_color = status_colors[status]
    category = categories[idx]
    address = random.choice(addresses)

    report = {
        "userMobile": "+919962351602",
        "imageUrl": image_urls[idx],
        "location": {
            "type": "Point",
            "coordinates": [
                round(random.uniform(79.90, 80.30), 6),  # longitude
                round(random.uniform(12.80, 13.20), 6)   # latitude
            ],
            "address": address
        },
        "category": category,
        "description": f"{category.capitalize()} issue reported near {address}.",
        "priority": random.randint(1, 3),
        "status": status,
        "statusColor": status_color,
        "createdAt": (datetime.now() - timedelta(days=random.randint(0, 30))),
        "pin": "2255"
    }

    # Insert into MongoDB reports collection
    reports_collection.insert_one(report)

print("✅ 500 BlueShield dummy reports inserted into MongoDB 'reports' collection!")
