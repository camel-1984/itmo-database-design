print("\n1. Выручка по категориям (Laptops, TVs, Cameras):");
db.orders.aggregate([
  { $unwind: '$items' },
  { $match: { 'items.category_name': { $in: ['Laptops', 'TVs', 'Cameras'] } } },
  { $group: { _id: '$items.category_name', total: { $sum: { $multiply: ['$items.price_at_order', '$items.quantity'] } } }},
  { $project: { category: '$_id', total: 1, _id: 0 }},
  { $sort: { total: -1 } }
]);

print("\n2. ТОП-5 клиентов по сумме заказов:");
db.orders.aggregate([
  { $group: { _id: '$user.id', name: { $first: '$user.full_name' }, total: { $sum: '$total' } }},
  { $project: { name: 1, total: 1, _id: 0 }},
  { $sort: { total: -1 } },
  { $limit: 5 }
]);

print("\n3. Загруженность объектов (кол-во сотрудников):");
db.facilities.aggregate([
  { $lookup: {
      from: 'employees',
      localField: 'id',
      foreignField: 'assignments.facility_id',
      as: 'staff'
  }},
  { $project: { 
      name: 1, 
      type: 1, 
      staff_count: { $size: '$staff' } 
  }},
  { $match: { staff_count: { $gt: 0 } } },
  { $sort: { staff_count: -1 } },
  { $limit: 10 }
]);
