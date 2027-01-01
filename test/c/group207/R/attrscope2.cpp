[[clang::suppress(1)]] int v14;
[[clang::annotate(1)]] int v15;[[clang::warn_unused_result(1)]] int q(); [[clang::warning("x","y")]] int q3(); [[clang::warning(1)]] int q4();[[gnu::section(1)]] int q5();
int main() { return 0; }
