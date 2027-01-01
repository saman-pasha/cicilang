struct S { int v; };
namespace n { typedef double D; }
int main() {
  S s{1};
  return (int)static_cast<n::D>(s);
}
