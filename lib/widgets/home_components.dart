part of '../pages/user/home_page.dart';

extension _HomePageComponents on _HomePageState {
  // SIDEBAR DESKTOP
  Widget buildSidebar() {
    return Container(
      width: 88,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 28),

          const Icon(
            Icons.ac_unit,
            color: primaryOrange,
            size: 34,
          ),

          const SizedBox(height: 40),

          // HOME
          _sidebarButton(
            Icons.home_outlined,
            0,
          ),

          // USER: KERANJANG
          if (!isAdmin)
            _sidebarButton(
              Icons.shopping_bag_outlined,
              1,
            ),

          // ADMIN: KELOLA PRODUK
          if (isAdmin)
            IconButton(
              tooltip: 'Kelola Produk',
              onPressed: openAdminProducts,
              icon: const Icon(
                Icons.inventory_2_outlined,
                color: primaryOrange,
                size: 27,
              ),
            ),

          // ADMIN: KELOLA KATEGORI
          if (isAdmin)
            IconButton(
              tooltip: 'Kelola Kategori',
              onPressed: openAdminCategories,
              icon: const Icon(
                Icons.category_outlined,
                color: primaryOrange,
                size: 27,
              ),
            ),

          // ADMIN: KELOLA PESANAN
          if (isAdmin)
            IconButton(
              tooltip: 'Kelola Pesanan',
              onPressed: openAdminOrders,
              icon: const Icon(
                Icons.receipt_long_outlined,
                color: primaryOrange,
                size: 25,
              ),
            ),

          const Spacer(),

          // PROFIL
          IconButton(
            tooltip: 'Profil',
            onPressed: openProfile,
            icon: const Icon(
              Icons.person_outline,
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget _sidebarButton(
    IconData icon,
    int index,
  ) {
    final selected = selectedMenu == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: IconButton(
        onPressed: () {
          updateSelectedMenu(index);

          if (!isAdmin && index == 1) {
            openCart();
          }
        },
        style: IconButton.styleFrom(
          backgroundColor:
              selected ? primaryOrange : Colors.transparent,
          foregroundColor:
              selected ? Colors.white : Colors.grey,
          fixedSize: const Size(52, 52),
        ),
        icon: Icon(
          icon,
          size: 23,
        ),
      ),
    );
  }

  // HEADER
  Widget buildHeader({
    bool compact = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            compact ? 'FoziMart' : 'Today Menu 😊',
            style: const TextStyle(
              color: darkText,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),

        if (!compact)
          SizedBox(
            width: 280,
            child: _searchField(),
          ),

        if (compact && !isAdmin)
          IconButton(
            onPressed: openCart,
            icon: Badge(
              label: Text('$totalCartItems'),
              isLabelVisible: totalCartItems > 0,
              child: const Icon(
                Icons.shopping_bag_outlined,
              ),
            ),
          ),

        IconButton(
          onPressed: openProfile,
          icon: const CircleAvatar(
            backgroundColor: Color(0xFFFFE8C2),
            child: Icon(
              Icons.person,
              color: primaryOrange,
            ),
          ),
        ),
      ],
    );
  }

  // SEARCH
  Widget _searchField() {
    return TextField(
      onChanged: updateSearchQuery,
      decoration: InputDecoration(
        hintText: 'Cari nama produk...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // BANNER
  Widget buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFE5C2),
            Color(0xFFFFF1DD),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 250;

          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, Welcome!',
                      style: TextStyle(
                        color: darkText,
                        fontSize: isNarrow ? 17 : 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Temukan frozen food favoritmu di FoziMart.',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Fresh • Praktis • Berkualitas',
                      style: TextStyle(
                        color: Color(0xFFDA8000),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(
                Icons.local_dining,
                size: isNarrow ? 40 : 70,
                color: primaryOrange,
              ),
            ],
          );
        },
      ),
    );
  }

  // FILTER KATEGORI HOME
  Widget buildCategories({
    bool horizontal = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kategori Produk',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: darkText,
          ),
        ),

        const SizedBox(height: 14),

        SizedBox(
          height: 45,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final selected =
                  selectedCategory == index;

              return ChoiceChip(
                label: Text(categories[index]),
                selected: selected,
                onSelected: (_) {
                  updateSelectedCategory(index);
                },
                selectedColor: primaryOrange,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: selected
                      ? Colors.white
                      : darkText,
                  fontWeight: FontWeight.w600,
                ),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // KARTU PRODUK
  Widget buildProductCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/detail',
                  arguments: {
                    'product': product,
                    'onAddToCart': () => addToCart(product),
                  },
                );
              },
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFFFFF1DD),
                  child: product.imageUrl != null &&
                          product.imageUrl!.isNotEmpty
                      ? Image.network(
                          product.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(
                            Icons.fastfood,
                            size: 55,
                            color: primaryOrange,
                          ),
                        )
                      : const Icon(
                          Icons.fastfood,
                          size: 55,
                          color: primaryOrange,
                        ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: darkText,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  formatRupiah(product.price),
                  style: const TextStyle(
                    color: primaryOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Stok: ${product.stock}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    // TOMBOL KERANJANG KHUSUS USER
                    if (!isAdmin)
                      Material(
                        color: primaryOrange,
                        borderRadius:
                            BorderRadius.circular(50),
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(50),
                          onTap: () =>
                              addToCart(product),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        ),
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

  // GRID PRODUK
  Widget buildProductGrid(int columns) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(
            color: primaryOrange,
          ),
        ),
      );
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          children: [
            Text(errorMessage),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: loadProducts,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (filteredProducts.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Text(
            'Produk tidak ditemukan.',
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredProducts.length,
      gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.77,
      ),
      itemBuilder: (context, index) {
        return buildProductCard(
          filteredProducts[index],
        );
      },
    );
  }

  // PANEL KERANJANG DESKTOP USER
  Widget buildCartPanel() {
    return Container(
      width: 310,
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'FoziMart Shopping',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Keranjang Belanja',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          Expanded(
            child: cart.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 60,
                          color: Colors.grey,
                        ),

                        SizedBox(height: 12),

                        Text(
                          'Keranjang masih kosong',
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    children: cart.entries.map((entry) {
                      final product =
                          products.firstWhere(
                        (item) =>
                            item.id == entry.key,
                      );

                      return Padding(
                        padding:
                            const EdgeInsets.only(
                          bottom: 16,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 55,
                              height: 55,
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFFFEBCF,
                                ),
                                borderRadius:
                                    BorderRadius.circular(
                                  12,
                                ),
                              ),
                              child: const Icon(
                                Icons.fastfood,
                                color: primaryOrange,
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                children: [
                                  Text(
                                    product.name,
                                    maxLines: 1,
                                    overflow:
                                        TextOverflow
                                            .ellipsis,
                                    style:
                                        const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),

                                  Text(
                                    'Jumlah: ${entry.value}',
                                  ),

                                  Text(
                                    formatRupiah(
                                      product.price *
                                          entry.value,
                                    ),
                                    style:
                                        const TextStyle(
                                      color:
                                          primaryOrange,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            IconButton(
                              onPressed: () =>
                                  removeFromCart(
                                product,
                              ),
                              icon: const Icon(
                                Icons
                                    .remove_circle_outline,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),

          const Divider(),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                formatRupiah(totalCartPrice),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: primaryOrange,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed:
                  cart.isEmpty ? null : openCart,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryOrange,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Lihat Keranjang',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TAMPILAN MOBILE
  Widget buildMobile() {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: backgroundColor,
        foregroundColor: darkText,
        elevation: 0,
        title: const Text(
          'FoziMart',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          // KERANJANG HANYA UNTUK USER
          if (!isAdmin)
            IconButton(
              onPressed: openCart,
              icon: Badge(
                label: Text('$totalCartItems'),
                isLabelVisible:
                    totalCartItems > 0,
                child: const Icon(
                  Icons.shopping_bag_outlined,
                ),
              ),
            ),

          // PROFIL
          IconButton(
            onPressed: openProfile,
            icon: const Icon(
              Icons.person_outline,
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: loadProducts,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            _searchField(),

            const SizedBox(height: 22),

            buildBanner(),

            const SizedBox(height: 25),

            buildCategories(
              horizontal: true,
            ),

            const SizedBox(height: 24),

            const Text(
              'Menu Produk',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),

            const SizedBox(height: 15),

            buildProductGrid(2),
          ],
        ),
      ),

      // NAVIGASI ADMIN DAN USER BERBEDA
      bottomNavigationBar:
          BottomNavigationBar(
        currentIndex: selectedMenu,
        selectedItemColor: primaryOrange,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          updateSelectedMenu(index);

          if (isAdmin) {
            switch (index) {
              case 0:
                // Home
                break;

              case 1:
                openAdminProducts();
                break;

              case 2:
                openAdminCategories();
                break;

              case 3:
                openAdminOrders();
                break;

              case 4:
                openProfile();
                break;
            }
          } else {
            switch (index) {
              case 0:
                // Home
                break;

              case 1:
                openCart();
                break;

              case 2:
                openProfile();
                break;
            }
          }
        },

        items: isAdmin
            ? const [
                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.home_outlined,
                  ),
                  label: 'Home',
                ),

                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.inventory_2_outlined,
                  ),
                  label: 'Produk',
                ),

                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.category_outlined,
                  ),
                  label: 'Kategori',
                ),

                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.receipt_long_outlined,
                  ),
                  label: 'Pesanan',
                ),

                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.person_outline,
                  ),
                  label: 'Profil',
                ),
              ]
            : const [
                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.home_outlined,
                  ),
                  label: 'Home',
                ),

                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.shopping_bag_outlined,
                  ),
                  label: 'Keranjang',
                ),

                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.person_outline,
                  ),
                  label: 'Profil',
                ),
              ],
      ),
    );
  }

  // TAMPILAN DESKTOP
  Widget buildDesktop() {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Row(
          children: [
            // SIDEBAR
            buildSidebar(),

            // KONTEN HOME
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    buildHeader(),

                    const SizedBox(height: 30),

                    buildBanner(),

                    const SizedBox(height: 32),

                    // FILTER KATEGORI HOME
                    buildCategories(),

                    const SizedBox(height: 28),

                    const Text(
                      'Menu Produk',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: darkText,
                      ),
                    ),

                    const SizedBox(height: 18),

                    LayoutBuilder(
                      builder: (
                        context,
                        constraints,
                      ) {
                        final columns =
                            constraints.maxWidth > 900
                                ? 3
                                : 2;

                        return buildProductGrid(
                          columns,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // PANEL KERANJANG KHUSUS USER
            if (!isAdmin)
              buildCartPanel(),
          ],
        ),
      ),
    );
  }
}