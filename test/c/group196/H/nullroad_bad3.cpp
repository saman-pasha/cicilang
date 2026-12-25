// a lambda gives the owner an object
#include <cstdlib>
struct kv { int k; own kv *next; }; struct sec { int n; own kv *kv_; };
int main() { own sec *l = nullptr; auto f = [&]() noexcept { l = (own sec *)calloc(1, sizeof(sec)); }; f(); if (l) { free(l); free(l); } return 0; }
