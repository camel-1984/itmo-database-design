import pandas as pd
from pymongo import MongoClient
import json
from datetime import datetime

MONGO_URI = "mongodb://root:password@localhost:27017/"
DB_NAME = "lab6_db"

def migrate():
    client = MongoClient(MONGO_URI)
    db = client[DB_NAME]
    
    for coll in ['users', 'products', 'facilities', 'orders', 'employees']:
        db[coll].delete_many({})

    print("Loading CSV files...")
    users_df = pd.read_csv('seed/csv/users.csv')
    categories_df = pd.read_csv('seed/csv/categories.csv')
    products_df = pd.read_csv('seed/csv/products.csv')
    facilities_df = pd.read_csv('seed/csv/facilities.csv')
    warehouses_df = pd.read_csv('seed/csv/warehouses.csv')
    pickup_points_df = pd.read_csv('seed/csv/pickup_points.csv')
    orders_df = pd.read_csv('seed/csv/orders.csv')
    order_items_df = pd.read_csv('seed/csv/order_items.csv')
    employees_df = pd.read_csv('seed/csv/employees.csv')
    positions_df = pd.read_csv('seed/csv/employee_positions.csv')
    assignments_df = pd.read_csv('seed/csv/employee_assignments.csv')

    print("Migrating users...")
    users_records = users_df.to_dict('records')
    db.users.insert_many(users_records)

    print("Migrating products...")
    products_merged = products_df.merge(categories_df, left_on='category_id', right_on='id', suffixes=('', '_cat'))
    products_merged = products_merged.rename(columns={'name_cat': 'category_name'})
    products_merged = products_merged.drop(columns=['id_cat'])
    db.products.insert_many(products_merged.to_dict('records'))

    print("Migrating facilities...")
    facilities_merged = facilities_df.copy()
    
    facilities_merged = facilities_merged.merge(warehouses_df, on='id', how='left')
    facilities_merged = facilities_merged.merge(pickup_points_df, on='id', how='left')
    
    facilities_list = []
    for _, row in facilities_merged.iterrows():
        doc = {
            "id": int(row['id']),
            "type": row['type'],
            "name": row['name'],
            "address": row['address']
        }
        if row['type'] == 'warehouse' and not pd.isna(row['capacity']):
            doc['capacity'] = int(row['capacity'])
        elif row['type'] == 'pickup_point' and not pd.isna(row['opening_hours']):
            doc['opening_hours'] = row['opening_hours']
        facilities_list.append(doc)
    db.facilities.insert_many(facilities_list)

    print("Migrating orders (this may take a while)...")
    
    product_map = {row['id']: {'name': row['name'], 'price': row['price'], 'category_name': row['category_name']} for _, row in products_merged.iterrows()}
    user_map = {row['id']: {'full_name': row['full_name'], 'email': row['email']} for _, row in users_df.iterrows()}
    facility_map = {row['id']: {'name': row['name'], 'address': row['address']} for _, row in facilities_df.iterrows()}

    order_docs = []
    for _, order in orders_df.iterrows():
        items = order_items_df[order_items_df['order_id'] == order['id']]
        item_list = []
        for _, item in items.iterrows():
            p_info = product_map.get(item['product_id'], {})
            item_list.append({
                "product_id": int(item['product_id']),
                "name": p_info.get('name'),
                "category_name": p_info.get('category_name'),
                "quantity": int(item['quantity']),
                "price_at_order": float(item['price_at_order'])
            })
        
        user_info = user_map.get(order['user_id'], {})
        facility_info = facility_map.get(order['pickup_point_id'], {})
        
        doc = {
            "id": int(order['id']),
            "created_at": order['created_at'],
            "status": order['status'],
            "total": float(order['total']),
            "user": {
                "id": int(order['user_id']),
                "full_name": user_info.get('full_name'),
                "email": user_info.get('email')
            },
            "pickup_point": {
                "id": int(order['pickup_point_id']),
                "name": facility_info.get('name'),
                "address": facility_info.get('address')
            },
            "items": item_list
        }
        order_docs.append(doc)
    
    if order_docs:
        db.orders.insert_many(order_docs)

    print("Migrating employees...")
    employees_merged = employees_df.merge(positions_df, left_on='position_id', right_on='id', suffixes=('', '_pos'))
    
    employee_docs = []
    for _, emp in employees_merged.iterrows():
        emp_assignments = assignments_df[assignments_df['employee_id'] == emp['id']]
        assign_list = []
        for _, assign in emp_assignments.iterrows():
            f_info = facility_map.get(assign['facility_id'], {})
            assign_list.append({
                "facility_id": int(assign['facility_id']),
                "facility_name": f_info.get('name'),
                "start_date": assign['start_date'],
                "end_date": assign['end_date'] if not pd.isna(assign['end_date']) else None
            })
            
        doc = {
            "id": int(emp['id']),
            "full_name": emp['full_name'],
            "email": emp['email'],
            "phone": emp['phone'],
            "hired_at": emp['hired_at'],
            "status": emp['status'],
            "position": {
                "name": emp['name'], # Changed from name_pos
                "salary": float(emp['salary'])
            },
            "assignments": assign_list
        }
        employee_docs.append(doc)
    
    if employee_docs:
        db.employees.insert_many(employee_docs)

    print("Migration completed successfully!")

if __name__ == "__main__":
    migrate()
