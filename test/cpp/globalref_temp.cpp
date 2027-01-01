/* A REFERENCE'S INITIALIZER (1.6.132): a namespace's non-const lvalue reference and a literal, refused in clang++'s words */
namespace n {
int &g = 4;
}
int main() { return n::g; }
