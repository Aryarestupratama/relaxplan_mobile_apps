/// Varian build aplikasi. `dev` untuk pengembangan, `prod` untuk rilis.
enum AppFlavor {
  dev,
  prod;

  bool get isDev => this == AppFlavor.dev;
}
