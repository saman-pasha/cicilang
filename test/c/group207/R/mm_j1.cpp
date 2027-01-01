struct S { int a; int f() { return a; } }; struct T : S { int b; };
typedef int (S::*PF)(); typedef int (T::*TF)(); typedef int S::*PD;
int k1(int a, PF p, int z); int k3(int a, TF p, TF q); int k4(PD p); int k5(PF p = nullptr);
int main() { return k1(1, nullptr, 7) + k3(1, &S::f, nullptr) + k4(nullptr) + k5() + k5(0); }
