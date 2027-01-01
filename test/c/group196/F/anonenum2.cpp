int seed(int);
namespace n { int q(); }
constexpr int a = seed(1);
constexpr int c = n::q();
enum Bad { A = 1, B = seed(2), C };
int main() { return C; }
