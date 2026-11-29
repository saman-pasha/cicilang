struct S { int v; };
namespace n { struct M { int v; }; }
int main() {
  S s{1};
  n::M m = static_cast<n::M>(s);
  return m.v;
}
