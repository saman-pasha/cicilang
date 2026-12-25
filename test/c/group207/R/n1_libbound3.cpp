#include <cstring>
constexpr int n = __builtin_strlen("abc"); int a[__builtin_strlen("abc")];
const int k = strlen("abc"); int a2[k]; int a3[k + strlen("ab")]; char a4[strlen("abc") == 3 ? 4 : 5];
int main() { return sizeof a / 4 - 3 + sizeof a2 / 4 - 3 + sizeof a3 / 4 - 5 + sizeof a4 - 4; }
