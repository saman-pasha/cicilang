#include <iostream>
#include <vector>
#include <cstdio>
class hb : public std::basic_iostream<char> { public: using std::basic_iostream<char>::basic_iostream; hb(std::streambuf *b) : std::basic_iostream<char>(b) {} virtual int width1(char_type c = 'x') { return sizeof(char_type) + (int)static_cast<char_type>(c); } int out(int); };
class hc : public hb { public: hc(std::streambuf *b, std::ios_base::openmode = std::ios_base::in | std::ios_base::out) : hb(b) {} int width1(char_type c) override { return (int_type)c + sizeof(int_type); } int out2(int); };
int hb::out(int k) { char_type a[2] = {'a', char_type('b')}; return a[k] + sizeof(char_type) + traits_type::eof(); }
int hc::out2(int k) { return (int)static_cast<char_type>(k) + sizeof(pos_type) + (int_type)2; }
struct V : std::vector<int> { using std::vector<int>::vector; size_type cnt() const { return (size_type)size() + sizeof(value_type); } value_type sum() { value_type s = 0; for (iterator i = begin(); i != end(); ++i) s += *i; for (const_reference r : *this) s += r; return s; } int pointer(int reference) { return reference * 2; } };
int size_type1(int value_type) { int size_type = 3, iterator = 2; return size_type * iterator + value_type; }
struct W { int event, pos_type; int f() { return pos_type * event; } };
static int mode(int, std::ios_base::openmode = std::ios_base::app) { return 1; }
int main() { hb b(std::cout.rdbuf()); hc c(std::cout.rdbuf()); hb *p = &c; V v{1, 2, 3}; W w{2, 3};
  printf("%d %d %d %d %d\n", b.width1(), p->width1('a'), b.out(1), c.out2(65), c.out(0)); printf("%zu %d %d %d %d %d\n", v.cnt(), v.sum(), v.pointer(4), size_type1(5), w.f(), mode(1)); }
