#include <iostream>
#include <string>
struct hb : std::basic_iostream<char> { using std::basic_iostream<char>::basic_iostream; hb(std::streambuf *b) : std::basic_iostream<char>(b) { std::printf("own\n"); } };
struct hr : hb { using hb::hb; using std::basic_iostream<char>::read; using std::basic_iostream<char>::write; std::istream &read(std::ostream &, int k) { std::printf("r%d\n", k); return *this; } std::ostream &write(int k) { std::printf("w%d\n", k); return *this; } };
int main() { hr h(std::cout.rdbuf()); h.write("abc\n", 4); h.write(3); h.read(std::cout, 5); char c[2]; std::string s("xy"); h.write(s.data(), (std::streamsize)s.size()); h.flush(); std::printf("%d\n", (int)h.good()); }
