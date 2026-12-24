int g = 3; int fn();
int main() { int k = 2; const double d = 2.0; float ff = 1; int arr[2]; int *p = &k;
  enum E4 : long { R6 = k };
  enum { Q6 = fn() };
  enum { P = 1, Q9 = P * k };
  auto l = [&] { enum { L1 = k }; };
  enum { D = (int) d };
  enum { F = (int) ff };
  enum { A = arr[0] };
  enum { S = sizeof(k), T };
  enum { V = *p };
  return 0; }
enum class F1 { A = g };
enum F2 : int { D = 1 / 0 };
