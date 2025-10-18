import 'package:flutter/material.dart';
import 'package:fl_componentes/models/models.dart';

class HeroFormProvider extends ChangeNotifier {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  HeroModel hero;

  HeroFormProvider(this.hero);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  set isLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  bool isValidForm() {
    return formKey.currentState?.validate() ?? false;
  }

  void updateHero(HeroModel newHero) {
    hero = newHero;
    notifyListeners();
  }

  void updateUI() {
    notifyListeners();
  }
}