import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';

// --- Models ---
class Product {
  final String id;
  final String name;
  final String description;
  final double price;

  Product({required this.id, required this.name, required this.description, required this.price});
}

// --- BLoC Events ---
abstract class ProductEvent {}
class LoadProducts extends ProductEvent {}

// --- BLoC State ---
abstract class ProductState {}
class ProductInitial extends ProductState {}
class ProductLoading extends ProductState {}
class ProductLoaded extends ProductState {
  final List<Product> products;
  ProductLoaded(this.products);
}
class ProductError extends ProductState {
  final String message;
  ProductError(this.message);
}

// --- BLoC Logic ---
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc() : super(ProductInitial()) {
    on<LoadProducts>((event, emit) async {
      emit(ProductLoading());
      try {
        // Simulating a backend request delay
        await Future.delayed(const Duration(seconds: 2));

        // Mock data representing backend response
        final products = [
          Product(id: '1', name: 'MacBook Pro', description: 'M3 Chip, 16GB RAM', price: 1999.99),
          Product(id: '2', name: 'iPhone 15', description: 'Titanium build, A17 Pro', price: 999.00),
          Product(id: '3', name: 'Sony WH-1000XM5', description: 'Industry leading noise canceling', price: 349.50),
        ];

        emit(ProductLoaded(products));
      } catch (e) {
        emit(ProductError("Failed to fetch products."));
      }
    });
  }
}

// --- Main Entry ---
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProductBloc()..add(LoadProducts()),
      child: MaterialApp(
        title: 'Flutter BLoC Master-Detail',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        home: const ProductListScreen(),
      ),
    );
  }
}

// --- Master View: Product List ---
class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Master')),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          if (state is ProductLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ProductLoaded) {
            return ListView.builder(
              itemCount: state.products.length,
              itemBuilder: (context, index) {
                final product = state.products[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    title: Text(product.name),
                    subtitle: Text('\$${product.price}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductDetailScreen(product: product),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          } else if (state is ProductError) {
            return Center(child: Text(state.message));
          }
          return const Center(child: Text('Press refresh to load products'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<ProductBloc>().add(LoadProducts()),
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

// --- Detail View: Product Details ---
class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.name, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text('\$${product.price}',
                style: const TextStyle(fontSize: 22, color: Colors.green, fontWeight: FontWeight.bold)),
            const Divider(height: 30),
            const Text('Description:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(product.description, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}