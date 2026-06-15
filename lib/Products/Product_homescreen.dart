import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'Product_api_services.dart';
import 'Product_details_page.dart';
import 'Product_model.dart';
import 'cart_manager.dart';
import 'Cart_bottom_sheet.dart';

class ProductsUi extends StatefulWidget {
  ProductsUi({super.key});

  @override
  State<ProductsUi> createState() => _ProductsUiState();
}

class _ProductsUiState extends State<ProductsUi> {

  List<Product> products = [];
  List<Product> filteredProducts = []; // For search and category filtering
  bool isLoading = false;
  bool isConnected = true;

  final TextEditingController _searchController = TextEditingController();

  int selectIndex = 0;

  List<dynamic> category = [
    "All",
    "Beauty",
    "Fragrances",
    "Furniture",
    "Groceries",
  ];

  void getAllProducts() async {
    try {
      setState(() {
        isLoading = true;
      });

      // Check internet connection
      final bool hasConn = await InternetConnectionChecker.instance.hasConnection;
      if (!hasConn) {
        setState(() {
          isConnected = false;
        });
        return;
      }

      final data = await ProductApi().fetchProducts();
      setState(() {
        products = data;
        filteredProducts = data;
        isConnected = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching products: $e')),
      );
      setState(() {
        isConnected = false;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getAllProducts();
  }

  Widget _buildNoInternetWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xff5A64B8).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 80,
                color: Color(0xff5A64B8),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "No Internet Connection",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Please check your internet connection and try again.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 180,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff5A64B8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 0,
                ),
                onPressed: getAllProducts,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh_rounded, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      "Retry",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 80,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: EdgeInsets.only(top: 10),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 45,
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: Colors.grey.shade500),
                      SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          onChanged: (value) {
                            setState(() {
                              filteredProducts = products.where((item) {
                                final title = item.title?.toLowerCase() ?? "";
                                final search = value.toLowerCase();
                                return title.contains(search); // search in title
                              }).toList();
                            });
                          },
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Search products...",
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 15),
              GestureDetector(
                onTap: () {
                  CartBottomSheet.show(context);
                },
                child: ValueListenableBuilder<List<Product>>(
                  valueListenable: CartManager.items,
                  builder: (context, cartItems, child) {
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.black87,
                          size: 28,
                        ),
                        if (cartItems.isNotEmpty)
                          Positioned(
                            right: -4,
                            top: -4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              child: Text(
                                '${cartItems.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : !isConnected
              ? _buildNoInternetWidget()
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.all(10),
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: AssetImage(
                              "assets/Gemini_Generated_Image_erpnh2erpnh2erpn.png",
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: List.generate(category.length, (index) {
                            return _category(
                                category[index],
                                    () {
                                  setState(() {
                                    selectIndex = index;
                                    if (category[index] == "All") {
                                      filteredProducts = products;
                                      return;
                                    }
                                    filteredProducts = products.where((item) {
                                      final itemCategory = item.category?.toLowerCase() ?? "";
                                      final selectedCategory = category[index].toLowerCase();
                                      return itemCategory == selectedCategory;
                                    }).toList(); //Category filter
                                  });
                                },
                                index
                            );
                          },),
                        ),
                      ),
                      SizedBox(height: 30),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          "Trending Products",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      // Grid view of products
                      GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: filteredProducts.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 280, // slightly increased to accommodate new interactive row
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemBuilder: (context, index) {
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductDetails(product: filteredProducts[index]),
                                ),
                              );
                            },
                            child: _productCard(index),
                          );
                        },
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }

  // beauty, fragrances, furniture, groceries
  Widget _category(String text,Function()? ontap, int index) {
    return GestureDetector(
      onTap: ontap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        margin: EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: selectIndex == index ? Color(0xff5A64B8) : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(70),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: selectIndex == index ? Colors.white : Colors.black87,
              fontSize: 16,
              fontWeight: selectIndex == index ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }



  // CHANGES NEED HERE
  // listview item
  Widget _productCard(int index) {
    final p = filteredProducts[index];
    final imageUrl = (p.images != null && p.images!.isNotEmpty)
        ? p.images![0]
        : "https://via.placeholder.com/300";
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              imageUrl,
              height: 130,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          Padding(
            padding: EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.title ?? "No Title",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 3),
                Text(
                  p.category ?? "Category",
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                SizedBox(height: 5),
                Text(
                  p.price != null
                      ? '\$${p.price!.toStringAsFixed(2)}'
                      : '\$0.00',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xff5A64B8),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Row(
                  children: [
                    ...List.generate(5, (i) {
                      double rate = p.rating?.toDouble() ?? 0.0;

                      if (rate >= i + 1) {
                        return Icon(Icons.star, color: Colors.amber, size: 16);
                      } else if (rate > i && rate < i + 1) {
                        return Icon(Icons.star_half, color: Colors.amber, size: 16);
                      } else {
                        return Icon(Icons.star_border, color: Colors.amber, size: 16);
                      }
                    }), //Rating stars
                    SizedBox(width: 4),
                    Text(
                      p.rating?.toString() ?? "0.0",
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      (p.stock ?? 0) > 10 ? "In Stock" : "Low Stock",
                      style: TextStyle(
                        color: (p.stock ?? 0) > 20 ? Colors.green : Colors.orange,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    ValueListenableBuilder<List<Product>>(
                      valueListenable: CartManager.items,
                      builder: (context, cartItems, _) {
                        final inCart = CartManager.isInCart(p);
                        return GestureDetector(
                          onTap: () {
                            if (inCart) {
                              CartManager.removeFromCart(p);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("${p.title} removed from cart"),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            } else {
                              CartManager.addToCart(p);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("${p.title} added to cart!"),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: inCart ? Colors.red.shade100 : const Color(0xff5A64B8).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              inCart ? Icons.shopping_bag : Icons.add_shopping_cart,
                              color: inCart ? Colors.red : const Color(0xff5A64B8),
                              size: 16,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
