#include <vector>
extern "C" int printf(const char *, ...);
struct J1{ std::vector<J1> a1; int n1=0; bool operator==(const J1&)const=default; };
int go1(){ J1 j1,k1; bool r1 = j1 == k1; j1.a1.push_back(k1); return r1 + (j1 == k1) * 2 + (j1 != k1) * 4; }
struct J2{ std::vector<J2> a2; int n2=0; bool operator==(const J2 &o2) const { return a2 == o2.a2 && n2 == o2.n2; } };
int go2(){ J2 j2,k2; bool r2 = j2 == k2; j2.a2.push_back(k2); return r2 + (j2 == k2) * 2 + (j2 != k2) * 4; }
struct J3{ std::vector<J3> a3; int n3=0; bool operator==(const J3&)const=default; };
int go3(){ J3 j3,k3; bool r3 = j3 == k3; j3.a3.push_back(k3); return r3 + (j3 == k3) * 2 + (j3 != k3) * 4; }
struct I4 { int k4; bool operator==(const I4 &) const = default; };
struct J4{ std::vector<I4> a4; int n4=0; bool operator==(const J4&)const=default; };
int go4(){ J4 j4,k4; bool r4 = j4 == k4; j4.a4.push_back(I4{1}); return r4 + (j4 == k4) * 2 + (j4 != k4) * 4; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
}
