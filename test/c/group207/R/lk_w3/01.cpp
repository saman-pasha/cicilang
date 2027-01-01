struct U {}; struct K1 { int ka(int) { return 11; } void run() {
  ka(U());
 } };
struct K2 {  void run() {
  ka(U());
 } };
inline int ka(const U &) { return 13; }
