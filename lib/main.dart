import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProductPage(),
    );
  }
}

class ProductPage extends StatelessWidget {
  Future<List<Product>> fetchProducts() async {
    final url = Uri.https('fakestoreapi.com', '/products');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((e) => Product.fromMap(e)).toList();
    } else {
      throw Exception("Failed to load products");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Products")),
      body: FutureBuilder<List<Product>>(
        future: fetchProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error loading data"));
          }

          final products = snapshot.data!;

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              return ProductCard(product: products[index]);
            },
          );
        },
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;

  ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(10),
      elevation: 4,
      child: Row(
        children: [
          // IMAGE
          Container(
            width: 120,
            height: 120,
            padding: EdgeInsets.all(10),
            child: Stack(
              children: [
                Image.network(product.image, fit: BoxFit.contain),

                // ⭐ Rating bottom-left
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Row(
                    children: [
                      Icon(Icons.star, color: Colors.orange, size: 16),
                      Text(product.rating.rate.toString()),
                    ],
                  ),
                )
              ],
            ),
          ),

          // DETAILS
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.bold)),

                  SizedBox(height: 5),

                  Text(product.description,
                      maxLines: 2, overflow: TextOverflow.ellipsis),

                  SizedBox(height: 5),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(product.category,
                          style: TextStyle(color: Colors.grey)),
                      Text("₹ ${product.price}",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////////////
// 🟢 MODEL CLASS
//////////////////////////////////////////////////////////

class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final String image;
  final double price;
  final Rating rating;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.image,
    required this.price,
    required this.rating,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      category: map['category'],
      image: map['image'],
      price: (map['price'] as num).toDouble(),
      rating: Rating.fromMap(map['rating']),
    );
  }
}

class Rating {
  final double rate;
  final int count;

  Rating({required this.rate, required this.count});

  factory Rating.fromMap(Map<String, dynamic> map) {
    return Rating(
      rate: (map['rate'] as num).toDouble(),
      count: map['count'],
    );
  }
}