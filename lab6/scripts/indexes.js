function analyzeIndex(name, query, sort = null, step = "ДО") {
    print("\n=== АНАЛИЗ [" + step + "] создания индекса: " + name + " ===");
    
    let findQuery = db.getCollection(name.split('.')[0]).find(query);
    if (sort) findQuery = findQuery.sort(sort);

    let stats = findQuery.explain("executionStats").executionStats;
    let stage = stats.executionStages.stage;
    
    let subStage = stats.executionStages.inputStage ? " -> " + stats.executionStages.inputStage.stage : "";

    print("Результат: " + stage + subStage);
    print("Время выполнения: " + stats.executionTimeMillis + " мс");
    print("Просмотрено документов: " + stats.totalDocsExamined);
}

analyzeIndex("users.email", {email: 'user00500@example.com'}, null, "ДО");
db.users.createIndex({email: 1});
analyzeIndex("users.email", {email: 'user00500@example.com'}, null, "ПОСЛЕ");

analyzeIndex("orders.status", {status: 'shipped'}, null, "ДО");
db.orders.createIndex({status: 1});
analyzeIndex("orders.status", {status: 'shipped'}, null, "ПОСЛЕ");

analyzeIndex("products", {category_name: 'Smartphones'}, {price: -1}, "ДО");
db.products.createIndex({category_name: 1, price: -1});
analyzeIndex("products", {category_name: 'Smartphones'}, {price: -1}, "ПОСЛЕ");

analyzeIndex("orders.user", {'user.id': 50}, {created_at: -1}, "ДО");
db.orders.createIndex({'user.id': 1, created_at: -1});
analyzeIndex("orders.user", {'user.id': 50}, {created_at: -1}, "ПОСЛЕ");
