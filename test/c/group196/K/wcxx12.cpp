#include <vector>
#include <string>
typedef unsigned long myu; typedef unsigned U2;
struct Z { typedef unsigned size_type; size_type size() const { return 1; } myu mu; };
int f(int argc, std::vector<int> &vv, std::string &s, Z &z, myu m, U2 u) {
  bool b = argc > sizeof(int);
  b = argc < m;
  b = argc < u;
  b = argc < z.size();
  b = argc < z.mu;
  b = argc < vv.size();
  b = argc < s.length();
  b = argc < s.size() - 1;
  b = argc < vv.size() + 1u;
  return b; }
