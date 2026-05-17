import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user.dart';
import '../models/group.dart';
import '../utils/constants.dart';

class AuthController extends ChangeNotifier {
  User? _user;
  Group? _group;
  String? _token;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  
  AuthController(String? initialToken) {
    if (initialToken != null) {
      _token = initialToken;
      ApiService.setToken(initialToken);
      _isAuthenticated = true;
      _loadUserData();
    }
  }
  
  User? get user => _user;
  Group? get group => _group;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  
  Future<void> _loadUserData() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await ApiService.getMe();
      if (response.containsKey('user')) {
        _user = User.fromJson(response['user']);
        if (response['group'] != null) {
          _group = Group.fromJson(response['group']);
        }
        _isAuthenticated = true;
      }
    } catch (e) {
      print('Erreur chargement user: $e');
      _isAuthenticated = false;
      _token = null;
      ApiService.clearToken();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> register(Map<String, dynamic> data) async {
    print('=== REGISTER ===');
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await ApiService.register(data);
      if (response.containsKey('token')) {
        _token = response['token'];
        _user = User.fromJson(response['user']);
        _group = Group.fromJson(response['group']);
        _isAuthenticated = true;
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, _token!);
        print('Inscription réussie');
      }
    } catch (e) {
      print('Erreur inscription: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> joinGroup(Map<String, dynamic> data) async {
    print('=== JOIN GROUP ===');
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await ApiService.joinGroup(data);
      if (response.containsKey('token')) {
        _token = response['token'];
        _user = User.fromJson(response['user']);
        _group = Group.fromJson(response['group']);
        _isAuthenticated = true;
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, _token!);
        print('Rejoint groupe avec succès');
      }
    } catch (e) {
      print('Erreur join group: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> login(String phone, String password) async {
    print('=== TENTATIVE DE CONNEXION ===');
    print('Téléphone: $phone');
    print('URL API: ${AppConstants.baseUrl}/login');
    
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await ApiService.login(phone, password);
      print('Réponse reçue: $response');
      
      if (response.containsKey('token')) {
        _token = response['token'];
        _user = User.fromJson(response['user']);
        _group = response['group'] != null ? Group.fromJson(response['group']) : null;
        _isAuthenticated = true;
        
        print('Connexion réussie ! User: ${_user?.name}');
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, _token!);
        print('Token sauvegardé');
      }
    } catch (e) {
      print('ERREUR de connexion: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
      print('=== FIN CONNEXION ===');
    }
  }
  
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await ApiService.logout();
    } catch (e) {
      // Ignorer les erreurs lors de la déconnexion
    } finally {
      _token = null;
      _user = null;
      _group = null;
      _isAuthenticated = false;
      ApiService.clearToken();
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.tokenKey);
      await prefs.remove(AppConstants.userKey);
      await prefs.remove(AppConstants.groupKey);
      
      _isLoading = false;
      notifyListeners();
    }
  }
}