import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api_services/APIServices.dart';
import '../core/provider/CoreBaseProvider.dart';
import '../core/utils/Support.dart';
import '../models/gallery/ResultAssets.dart';

class BaseProvider extends CoreBaseProvider {
  Map<String, String> registerForm = {};
  bool isLocationFetching = true;
  bool isShowFilter = false;
  String filePath1 = "";

  final AudioPlayer _audioPlayer = AudioPlayer();
  List<ResAssets> playlist = [];
  int currentIndex = -1;
  bool isPlaying = false;

  AudioPlayer get audioPlayer => _audioPlayer;

  BaseProvider(context, screen, data) : super(context, null) {
    format2025Menu1();
    isAPILoading = true;
    isLocationFetching = true;
    isShowFilter = false;
    if (screen == "register") {}
    if (screen == "Home") {}
    if (screen == "audio") {
      accessAudioListList(data);
    }
  }

  updateRemoveSplash() {
    Constants.showSplash = false;
    notifyListeners();
  }

  //MainHome
  String selectedMenu = "Home";
  int bottomTabIndex = 0;

  int pageSize = 20;
  int currentPage = 0;
  bool hasMoreData = true;
  bool moreLoading = false;

  String currentScreen = "";

  reloadScreen() {
    notifyListeners();
  }

  updateScreen(String screen) {
    selectedMenu = screen;
    notifyListeners();
  }

  accessAudioListList(type) {
    APIServices().getAccessAudios(pageSize, currentPage, type).then((response) {
      List<ResAssets> audioFiles = response.data;

      if (currentPage == 1) {
        playlist.clear();
      }
      playlist.addAll(audioFiles);

      notifyListeners();
      if (audioFiles.isNotEmpty) {
        currentPage++;
        accessAudioListList(type);
      }
    });
  }

  loadAudioList() {}

  void loadTrack(int index, String url) async {
    currentIndex = index;
    if (currentIndex != -2) {
      url = playlist[index].fullAudioPath.toString();
    }
    isPlaying = true;
    notifyListeners();
    await _audioPlayer.setUrl(url);
    await _audioPlayer.play();
  }

  void pause() async {
    await _audioPlayer.pause();
    isPlaying = false;
    notifyListeners();
  }

  void play() async {
    await _audioPlayer.play();
    isPlaying = true;
    notifyListeners();
  }

  void playPause() async {
    if (isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
    isPlaying = !isPlaying;
    notifyListeners();
  }

  void nextTrack() {
    if (currentIndex < playlist.length - 1) {
      loadTrack(currentIndex + 1, "");
      playPause();
    }
  }

  void previousTrack() {
    if (currentIndex > 0) {
      loadTrack(currentIndex - 1, "");
      playPause();
    }
  }

  // final List<String> _selectedCategories = [];

  // List<String> get selectedCategories => _selectedCategories;

  // /// Check if first-time user
  // bool get isEmpty => _selectedCategories.isEmpty;

  // /// Load saved categories from SharedPreferences
  // Future<void> loadCategories() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final saved = prefs.getStringList("selected_categories") ?? [];
  //   _selectedCategories.clear();
  //   _selectedCategories.addAll(saved);
  //   notifyListeners();
  // }

  // Future<void> toggleCategorySelection(String categoryId) async {
  //   final prefs = await SharedPreferences.getInstance();

  //   // Get current selection
  //   List<String> selectedCategories =
  //       prefs.getStringList("selected_categories") ?? [];

  //   if (selectedCategories.contains(categoryId)) {
  //     // Unselect
  //     selectedCategories.remove(categoryId);
  //   } else {
  //     // Select
  //     selectedCategories.add(categoryId);
  //   }

  //   // Save updated list
  //   await prefs.setStringList("selected_categories", selectedCategories);

  //   print("Selected Categories: $selectedCategories");

  // }

  // /// Load saved categories
  // Future<List<String>> getSelectedCategories() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   return prefs.getStringList("selected_categories") ?? [];
  // }

  // /// Clear all selections
  // Future<void> clear() async {
  //   _selectedCategories.clear();
  //   notifyListeners();
  //   final prefs = await SharedPreferences.getInstance();
  //   prefs.remove("selected_categories");
  // }

  final List<String> _selectedCategories = [];

  List<String> get selectedCategories => _selectedCategories;

  /// Check if first-time user
  bool get isEmpty => _selectedCategories.isEmpty;

  /// Load saved categories from SharedPreferences
  Future<void> loadCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList("selected_categories") ?? [];
    _selectedCategories.clear();
    _selectedCategories.addAll(saved);
    notifyListeners();
  }

  /// Toggle select/unselect a category
  Future<void> toggleCategorySelection(String categoryId) async {
    final prefs = await SharedPreferences.getInstance();

    if (_selectedCategories.contains(categoryId)) {
      _selectedCategories.remove(categoryId);
    } else {
      _selectedCategories.add(categoryId);
    }

    // Save updated list in SharedPreferences
    await prefs.setStringList("selected_categories", _selectedCategories);

    print("Selected Categories: $_selectedCategories");

    // Notify UI to rebuild
    notifyListeners();
  }

  /// Load saved categories from SharedPreferences (helper)
  Future<List<String>> getSelectedCategories() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList("selected_categories") ?? [];
  }

  /// Clear all selections
  Future<void> clear() async {
    _selectedCategories.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.remove("selected_categories");
  }
}
