// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Dellala';

  @override
  String get splashTitle1 => 'Achetez et vendez des articles d\'occasion';

  @override
  String get splashDesc1 =>
      'Rejoignez le plus grand\nmarché de seconde main en Algérie.';

  @override
  String get getStarted => 'Commencer';

  @override
  String get skip => 'Passer';

  @override
  String get splashTitle2 => 'Découvrez et vendez facilement';

  @override
  String get splashDesc2 =>
      'Explorez des articles uniques et publiez\nles vôtres en quelques étapes.';

  @override
  String get next => 'Suivant';

  @override
  String get splashTitle3 => 'Commencez à explorer Dellala';

  @override
  String get splashDesc3 =>
      'Découvrez des articles uniques et publiez les vôtres\nfacilement. Rejoignez la communauté ou naviguez en invité.';

  @override
  String get diverseSelection => 'Large sélection d’articles';

  @override
  String get easyListing => 'Publication facile';

  @override
  String get login => 'Se connecter';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get continueAsGuest => 'Continuer en tant qu\'invité';

  @override
  String get welcome => 'Bienvenue sur Dellala';

  @override
  String get signInToContinue => 'Connectez-vous pour continuer vos achats';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get enterEmail => 'Entrez votre e-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get enterPassword => 'Entrez votre mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get signIn => 'Se connecter';

  @override
  String get noAccount => 'Vous n\'avez pas de compte ? ';

  @override
  String get usernameRequired => 'Veuillez entrer votre nom d\'utilisateur';

  @override
  String get usernameShort =>
      'Le nom d\'utilisateur doit contenir au moins 3 caractères';

  @override
  String get emailRequired => 'Veuillez entrer votre e-mail';

  @override
  String get emailInvalid => 'Veuillez entrer un e-mail valide';

  @override
  String get phoneRequired => 'Veuillez entrer votre numéro de téléphone';

  @override
  String get phoneInvalid => 'Veuillez entrer un numéro valide';

  @override
  String get passwordRequired => 'Veuillez entrer votre mot de passe';

  @override
  String get passwordShort =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get confirmPasswordRequired => 'Veuillez confirmer votre mot de passe';

  @override
  String get passwordsNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get selectCity => 'Sélectionnez votre ville';

  @override
  String get cityRequired => 'Veuillez sélectionner votre ville';

  @override
  String get signupSuccess => 'Inscription réussie !';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get enterUsername => 'Entrez votre nom d\'utilisateur';

  @override
  String get phone => 'Numéro de téléphone';

  @override
  String get enterPhone => 'Entrez votre numéro de téléphone';

  @override
  String get location => 'Localisation';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get homeTitle => 'Votre marketplace';

  @override
  String get searchHint => 'Recherchez des produits ici';

  @override
  String get homeBannerTitle => 'Donnez une seconde vie à vos objets';

  @override
  String get homeBannerDesc =>
      'Achetez malin. Économisez. Réduisez le gaspillage.';

  @override
  String get publicity => 'Publicité';

  @override
  String get sponsored => 'Sponsorisé';

  @override
  String get visit => 'Visiter';

  @override
  String get categories => 'Catégories';

  @override
  String get seeAll => 'Voir tout';

  @override
  String get status => 'Statut';

  @override
  String get discover => 'Découvrir';

  @override
  String get productDescription => 'Description du produit';

  @override
  String get noDescription => 'Aucune description disponible';

  @override
  String get messageSeller => 'Contacter le vendeur';

  @override
  String get wishlistRemoved => 'Retiré de la liste de souhaits';

  @override
  String get myWishlist => 'Ma liste de souhaits';

  @override
  String get clearWishlist => 'Vider la liste';

  @override
  String get clearConfirm =>
      'Êtes-vous sûr de vouloir supprimer tous les articles ?';

  @override
  String get cancel => 'Annuler';

  @override
  String get clearAll => 'Tout supprimer';

  @override
  String get wishlistEmpty => 'Votre liste de souhaits est vide';

  @override
  String get wishlistHint =>
      'Ajoutez les articles que vous aimez à votre liste';

  @override
  String get startShopping => 'Commencer les achats';

  @override
  String wishlistCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles dans votre liste',
      one: '1 article dans votre liste',
      zero: 'Aucun article dans votre liste',
    );
    return '$_temp0';
  }

  @override
  String get maxImages => 'Vous pouvez télécharger jusqu\'à 5 images';

  @override
  String remainingImages(Object count) {
    return 'Seulement $count images ajoutées (maximum 5 au total)';
  }

  @override
  String get itemNameRequired => 'Veuillez entrer le nom de l\'article';

  @override
  String get categoryRequired => 'Veuillez sélectionner une catégorie';

  @override
  String get priceRequired => 'Veuillez entrer un prix';

  @override
  String get locationRequired => 'Veuillez sélectionner un lieu';

  @override
  String get publishSuccess => 'Article publié avec succès !';

  @override
  String get publishItem => 'Publier l\'article';

  @override
  String get uploadImages => 'Téléchargez les images de votre produit';

  @override
  String get addPhotos => 'Ajoutez jusqu\'à 5 photos';

  @override
  String get upload => 'Télécharger les images';

  @override
  String get itemName => 'Nom de l\'article';

  @override
  String get enterItemName => 'Entrez le nom de l\'article';

  @override
  String get category => 'Catégorie';

  @override
  String get selectCategory => 'Sélectionnez une catégorie';

  @override
  String get description => 'Description';

  @override
  String get describeItem => 'Décrivez votre article...';

  @override
  String get price => 'Prix';

  @override
  String get currency => 'DZD';

  @override
  String get enterPrice => 'Entrez le prix en DZD';

  @override
  String get messages => 'Messages';

  @override
  String get back => 'Retour';

  @override
  String get following => 'Abonnements';

  @override
  String get followers => 'Abonnés';

  @override
  String get publications => 'Publications';

  @override
  String get follow => 'Suivre';

  @override
  String get message => 'Message';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get profileUpdated => 'Profil mis à jour avec succès';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get navHome => 'Accueil';

  @override
  String get navWishlist => 'Favoris';

  @override
  String get navAdd => 'Ajouter';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profil';

  @override
  String get viewProfile => 'Voir le profil';

  @override
  String get settings => 'Paramètres';

  @override
  String get aboutUs => 'À propos';

  @override
  String get helpSupport => 'Aide et support';

  @override
  String get logout => 'Déconnexion';

  @override
  String get aboutTitle => 'À propos';

  @override
  String get aboutDescription =>
      'Dellala est une plateforme fiable pour acheter et vendre des articles d’occasion en Algérie.';

  @override
  String get aboutMissionTitle => 'Notre mission';

  @override
  String get aboutMissionDesc =>
      'Rendre le commerce de seconde main simple, sûr et accessible à tous.';

  @override
  String get aboutWhyTitle => 'Pourquoi choisir Dellala';

  @override
  String get aboutWhy1 => 'Facile à utiliser';

  @override
  String get aboutWhy2 => 'Transactions sécurisées';

  @override
  String get aboutWhy3 => 'Grande communauté';

  @override
  String get aboutWhy4 => 'Marché local';

  @override
  String get aboutContactTitle => 'Contactez-nous';

  @override
  String get aboutEmail => 'E-mail';

  @override
  String get aboutPhone => 'Téléphone';

  @override
  String get helpTitle => 'Aide et support';

  @override
  String get faqTitle => 'Questions fréquentes';

  @override
  String get faqQ1 => 'Comment créer un compte ?';

  @override
  String get faqQ2 => 'Comment publier un produit ?';

  @override
  String get faqQ3 => 'Comment contacter un vendeur ?';

  @override
  String get contactSupportTitle => 'Contacter le support';

  @override
  String get reportProblemTitle => 'Signaler un problème';

  @override
  String get reportProblemDesc =>
      'Envoyez-nous votre problème et nous vous répondrons rapidement.';

  @override
  String get termsTitle => 'Conditions générales';

  @override
  String get privacyTitle => 'Politique de confidentialité';

  @override
  String get messageSentSuccessfully => 'Message Envoyez avec succès';

  @override
  String get pleaseLogInFirst => 'please log in first';

  @override
  String get unfollow => 'Ne plus suivre';

  @override
  String get error => 'Erreur';

  @override
  String get cannotMessageYourself =>
      'Vous ne pouvez pas vous envoyer de message';

  @override
  String get productDeleted => 'Produit supprimé avec succès';

  @override
  String get productDeleteFailed => 'Échec de la suppression du produit';

  @override
  String get deleteProduct => 'Supprimer le produit';

  @override
  String get deleteProductConfirm =>
      'Êtes-vous sûr de vouloir supprimer ce produit?';

  @override
  String get notLoggedIn => 'Vous n\'êtes pas connecté';
}
