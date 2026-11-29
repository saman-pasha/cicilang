// libc++'s exception classes laid as clang++ lays them (1.6.68): a member of a header's class loads that class, so
// std::runtime_error holds its __imp_ -- objects of them on the stack, in an array, as a member, copied, assigned, thrown
// and caught by a non-const reference, through a block's typedef, and their sizes
#include <cstdio>
#include <stdexcept>
#include <string>
struct P { std::runtime_error e; int k; P() : e("held"), k(7) {} };
int main() {
  std::printf("%zu %zu %zu %zu\n", sizeof(std::runtime_error), sizeof(std::logic_error), sizeof(std::out_of_range), alignof(std::runtime_error));
  std::runtime_error r("x"); std::logic_error le("y"); std::printf("%s %s\n", r.what(), le.what());
  std::runtime_error a[2] = {std::runtime_error("a0"), std::runtime_error("a1")};
  std::printf("%s %s %zu\n", a[0].what(), a[1].what(), sizeof a);
  P p; std::printf("%s %d %zu\n", p.e.what(), p.k, sizeof(P));
  try { throw std::runtime_error("re"); } catch (std::runtime_error &e) { std::printf("%s\n", e.what()); }
  try { throw std::out_of_range("oor"); } catch (std::logic_error &e) { std::printf("%s\n", e.what()); }
  try { throw std::overflow_error("ovf"); } catch (std::runtime_error &e) { std::printf("%s\n", e.what()); }
  std::runtime_error c = a[1]; c = a[0]; std::printf("%s\n", c.what());
  std::string s("str"); std::invalid_argument ia(s); std::printf("%s %zu\n", ia.what(), sizeof ia);
  typedef std::runtime_error RE; try { throw RE("bt"); } catch (RE &e) { std::printf("%s\n", e.what()); }
  using LE = std::logic_error; LE *q = new LE("heap"); std::printf("%s\n", q->what()); delete q;
  return 0;
}
