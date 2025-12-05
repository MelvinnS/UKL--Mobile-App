import '../models/book_model.dart';

class DummyData {
  static List<BookModel> books = [
    BookModel(
      id: 1,
      title: "Malioboro at midnight",
      overview: "Konsep, model, dan isu strategis di Indonesia",
      publisher: "Dr. Rahmat Fadhli, Ed.M.",
      status: "Available",
      voteAverage: 5.0,
      posterPath: "assets/Pmalioboro.jpg"
    ),
    BookModel(
      id: 2,
      title: "3726 MDPL",
      overview: "Ken Arok dalam pusaran konstelasi konflik Panjalu-Jenggala dan strategi rumit, massif dan jitu Ken Arok mencapai kekuasaan",
      publisher: "Otto Sukatno",
      status: "Available",
      voteAverage: 5.0,
      posterPath: "assets/P3726mdpl.jpg"
    ),
    BookModel(
      id: 3,
      title: "5cm",
      overview: "Panduan lengkap untuk mengembangkan aplikasi mobile dengan Flutter",
      publisher: "Tech Publisher",
      status: "Available",
      voteAverage: 4.5,
      posterPath: "assets/P5cm.jpg",
    ),
    BookModel(
      id: 4,
      title: "Bandung After Rain",
      overview: "Pengantar ilmu data dan analitik untuk pemula",
      publisher: "Data Press",
      status: "Borrowed",
      voteAverage: 4.8,
      posterPath: "assets/Pbandungafterrain.jpg"
    ),
    BookModel(
      id: 5,
      title: "Rumah Untuk Rames",
      overview: "Prinsip-prinsip desain antarmuka pengguna yang modern",
      publisher: "Design Books",
      status: "Available",
      voteAverage: 4.2,
      posterPath: "assets/Prumahuntukalie.jpg"
    ),
  ];

  static List<BookModel> getRecentlyAccessed() {
    return books.take(2).toList();
  }

  static List<BookModel> getRecommendations() {
    return books.where((book) => book.voteAverage >= 4.5).toList();
  }

  static List<BookModel> getPopular() {
    return books.take(3).toList();
  }
}
