struct Ex{int k; explicit Ex(int x):k(x){}}; struct Gd { int g; Gd() : g(1) { } Gd(int a, int b = 2) : g(a + b) { } };
struct O{ int m = 3;
  Ex v{};
  Ex w = {};
  Ex x = Ex();
  Ex y = 5;
  Ex z{5};
  Ex q = {5};
  Ex c{1, 2};
  Ex d{m};
  Ex e = static_cast<Ex>(m);
  Gd f{}; Gd g = {1, 2}; Gd h = 5; Gd i{m, m}; Gd j = Gd(3); Gd k = f;
  Gd l{"a"};
  Gd n = {1, 2, 3};
  O(int);
};
struct P { Ex v{};
  P(int t) : v(t) { } };
int main() { P p(4); }
