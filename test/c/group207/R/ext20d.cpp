// A USING ENUM BEFORE A RANGE-FOR WITH AN INITIALIZER AT C++17 (1.6.219)
enum class Mode { Read, Write };
int main() {
  using enum Mode;
  int xs[3] = { 1, 2, 3 }, t = 0;
  for (int k = 2; int x : xs) t += x * k;
  auto pick = []<class T>(T a) { return a; };
  return t + pick(1) + (int)Write;
}
