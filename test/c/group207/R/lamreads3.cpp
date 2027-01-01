// ... a value cast to void takes the object, and is not read.
struct Q { int q; Q(int x) : q(x) {} };
enum class C : int { a };
int main() { const int kc = 7; const bool kb = true;
  auto a = [] { (void)kc; };
  auto b = [] { kc; };
  auto c = [] { static_cast<void>(kc); };
  return 0; }
