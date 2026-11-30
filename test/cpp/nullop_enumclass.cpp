enum class F { A };
int main() { F f = F::A; return f << nullptr; }
