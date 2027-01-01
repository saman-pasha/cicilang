auto c = [](auto k) {
  char q = 300;
  return k;
};
namespace n { namespace m { auto c = [](auto k) { char q = 300; return k; }; } }
int main() {
  c(3);
  n::m::c(4);
}
