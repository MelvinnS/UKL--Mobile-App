import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../data/dummy_data.dart';
import 'detail_content_page.dart';
import 'timeline_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  final PageController _pageController = PageController(); //kontrol pageview
  final GlobalKey<TimelinePageState> _timelineKey = GlobalKey<TimelinePageState>();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose(); //hapus kontrol 
  }

  Color _getNavbarColor() {
    // gradiasi merah navbar
    if (_currentIndex == 0) {
      return const Color(0xFF8B0000).withOpacity(0.95); // Dark red yang menyatu dengan gradient
    }
    // Halaman lain tetap hitam
    return const Color(0xFF181818);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: [
          HomeContent(
            onAddBook: (book) {
              // Tambahkan buku ke linimasa
              _timelineKey.currentState?.addBook(book);
              // Pindah ke halaman linimasa
              setState(() {
                _currentIndex = 1;
                _pageController.animateToPage(
                  1,
                  duration: const Duration(milliseconds: 300), //animasi 
                  curve: Curves.easeInOut,
                );
              });
            },
          ),
          TimelinePage(key: _timelineKey),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: AnimatedContainer( //fade out warna navbar
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: _getNavbarColor(),
          border: Border(
            top: BorderSide(
              color: _currentIndex == 0
                  ? const Color(0xFFDC143C).withOpacity(0.3) //nvbar home
                  : const Color(0xFF2A2A2A), //nvbar selain home
              width: 0.5,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300), //animasi pindah navbar
                curve: Curves.easeInOut,
              );
            });
          },
          
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: const Color(0xFF1DB954),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            //icon 
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.timeline),
              label: 'Linimasa',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

//======

//BAGIAN UI HOME 
class HomeContent extends StatefulWidget {
  final Function(BookModel)? onAddBook;

  const HomeContent({super.key, this.onAddBook});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final TextEditingController _searchController = TextEditingController();//SEARCH
  final PageController _carouselController = PageController();//CARAOUSEL
  int _currentCarouselIndex = 0;

  @override
  void initState() {
    super.initState();
    _carouselController.addListener(() {
      final page = _carouselController.page?.round() ?? 0;
      if (page != _currentCarouselIndex) {
        setState(() {
          _currentCarouselIndex = page;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose(); //hapus search
    _carouselController.dispose(); //hapus carausel
    super.dispose();
  }

  void _selectImagePath(Function(String) onImageSelected) {
    final imagePathController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF181818),
        title: const Text(
          'Masukkan Path Gambar',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: imagePathController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Contoh: assets/P5cm.jpg',
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFF1E1E1E),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
  onPressed: () {
    if (imagePathController.text.isNotEmpty) {
      onImageSelected(imagePathController.text);
      Navigator.pop(context);
    }
  },

  style: ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF1DB954),
    foregroundColor: Colors.white, // <-- WAJIB agar teks muncul
  ),
  child: const Text(
    'OK',
    style: TextStyle(
      fontWeight: FontWeight.bold,
      color: Colors.white, // <-- Paksa warna teks putih
    ),
  ),
),

        ],
      ),
    );
  }

  void _showAddBookModal() {
    final titleController = TextEditingController();
    final overviewController = TextEditingController();
    final publisherController = TextEditingController();
    final statusController = TextEditingController(text: 'Available');
    final voteController = TextEditingController(text: '4.0');
    String? selectedImagePath;


//=========
    showModalBottomSheet( //UI TAMBAH BUKU
      context: context, //nampilin dari bawah(digeser)
      isScrollControlled: true,
      backgroundColor: const Color(0xFF181818),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),

          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Tambah Buku',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                // Book Cover Image Section
                const Text(
                  'Cover Buku',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    _selectImagePath((path) { //fungsi pilih gambar
                      setModalState(() {
                        selectedImagePath = path;
                      });
                    });
                  }, 
                  child: Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: selectedImagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12), //gambar membulat
                            child: Image.asset(
                              selectedImagePath!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Icon(
                                    Icons.image,
                                    size: 60,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          )
                        : const Center( //icon kalo blm milih foto
                            child: Icon(
                              Icons.image,
                              size: 60,
                              color: Colors.grey,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),
                TextField(
                  controller: titleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Judul',
                    labelStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12), //ngatur jarak antar field
                TextField(
                  controller: overviewController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Overview',
                    labelStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                TextField(
                  controller: publisherController, //hubungin input ke controller publisher
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Publisher',
                    labelStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                TextField(
                  controller: statusController, //controller buat input status
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Status',
                    labelStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),


                const SizedBox(height: 12),
                TextField( //same but for rating
                  controller: voteController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Rating',
                    labelStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    if (selectedImagePath == null || selectedImagePath!.isEmpty) {  //harus pilih cover br bs lanjut
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Harap pilih cover buku'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    final newBook = BookModel( //buat objek buku baru nya
                      id: DateTime.now().millisecondsSinceEpoch,
                      title: titleController.text,
                      overview: overviewController.text,
                      publisher: publisherController.text,
                      status: statusController.text,
                      voteAverage: double.tryParse(voteController.text) ?? 4.0,
                      posterPath: selectedImagePath!,
                    );

                  
                    if (widget.onAddBook != null) {
                      widget.onAddBook!(newBook);
                    }
                    Navigator.pop(context); //close kl udah selesai
                  },
                  style: ElevatedButton.styleFrom( //ui tombol
                    backgroundColor: const Color(0xFF1DB954),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Tambah',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          // Gradient merah dari bawah ke tengah
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    const Color(0xFF8B0000).withOpacity(0.8), // Dark red
                    const Color(0xFFDC143C).withOpacity(0.6), // Crimson
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          // Content
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header dengan Digital Library dan Profile
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Digital Library',
                        style: TextStyle(
                          color: Color(0xFF1DB954),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.grey,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
                // Search Bar dan Tombol New
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E1E),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Find Your Fav Book',
                              hintStyle: const TextStyle(color: Colors.grey),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              prefixIcon: const Icon(Icons.search, color: Colors.grey),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _showAddBookModal,
                            borderRadius: BorderRadius.circular(12),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              child: Text(
                                'New',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),



                const SizedBox(height: 16),
                // Carousel Slider
                SizedBox(
                  height: 220,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _carouselController,
                        itemCount: DummyData.books.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentCarouselIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          final book = DummyData.books[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    book.posterPath,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: const Color(0xFF2A2A2A),
                                        child: const Icon(
                                          Icons.image,
                                          size: 80,
                                          color: Colors.grey,
                                        ),
                                      );
                                    },
                                  ),
                                  // Gradient overlay untuk mulus
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          Colors.black.withOpacity(0.3),
                                        ],
                                        stops: const [0.6, 1.0],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      // Lihat Lainnya di kanan bawah
                      Positioned(
                        right: 24,
                        bottom: 16,
                        child: GestureDetector(
                          onTap: () {
                            // Action untuk Lihat Lainnya
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Lihat Lainnya...',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Last Opened Section
                _buildSection(
                  title: 'Last Opened',
                  books: DummyData.getRecentlyAccessed(),
                ),
                const SizedBox(height: 24),
                // Recomendation Section 1
                _buildSection(
                  title: 'Recomendation',
                  books: DummyData.getRecommendations(),
                ),
                const SizedBox(height: 24),
                // Recomendation Section 2 (dengan buku yang berbeda)
                _buildSection(
                  title: 'Popular',
                  books: DummyData.books.where((book) => 
                    !DummyData.getRecommendations().contains(book)
                  ).take(2).toList(),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required List<BookModel> books}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 250,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailContentPage(book: book),
                    ),
                  );
                },
                child: Container(
                  width: 140,
                  margin: const EdgeInsets.only(right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          book.posterPath,
                          width: 140,
                          height: 180,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 140,
                              height: 180,
                              color: const Color(0xFF1E1E1E),
                              child: const Icon(
                                Icons.image,
                                size: 50,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Judul buku - bold white
                      Text(
                        book.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Penulis - grey
                      Text(
                        book.publisher,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}