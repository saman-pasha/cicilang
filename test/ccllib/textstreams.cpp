// the twin of textstreams.c over std:: (1.6.130): clang++ builds it over libc++ and it prints textstreams.expect
#include <bitset>
#include <cstdio>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <memory>
#include <sstream>
#include <string>
#include <string_view>
#include <unistd.h>

int main() {
    std::string s = "hello";
    std::string_view v = "view";
    std::bitset<10> b = 37;
    std::cout << s << " " << v << " " << b << std::endl;
    std::cout << std::setw(8) << std::setfill('.') << s << "|" << std::endl;
    std::cout << std::setw(7) << v << "|" << std::endl;
    std::cout << std::setw(12) << b << "|" << std::endl;
    std::cout << std::setfill(' ');
    std::string e;
    std::string_view ev;
    std::cout << "[" << e << "][" << ev << "]" << std::endl;
    std::string big = "a string that is longer than the fifteen characters of the small form";
    std::cout << big << std::endl;
    std::string t = b.to_string();
    std::cout << t << " " << t.size() << std::endl;
    std::bitset<70> wide;
    wide.set(69);
    wide.set(0);
    std::cout << wide << std::endl;
    std::string tw = wide.to_string();
    std::cout << tw << " " << tw.size() << std::endl;

    std::stringstream in;
    in << "alpha beta\ngamma delta;rest of it\n\nlast";
    std::string w;
    in >> w;
    std::cout << w << std::endl;
    std::getline(in, w);
    std::cout << "[" << w << "]" << std::endl;
    std::getline(in, w, ';');
    std::cout << "[" << w << "]" << std::endl;
    int lines = 0;
    while (std::getline(in, w)) { std::cout << "<" << w << ">"; lines++; }
    std::cout << std::endl << lines << " " << (in ? "good" : "failed") << " [" << w << "]" << std::endl;

    std::stringstream words;
    words << "  one two\tthree\n four  ";
    int n = 0;
    while (words >> w) { std::cout << w << "(" << w.size() << ")"; n++; }
    std::cout << std::endl << n << " " << (!words ? 1 : 0) << " [" << w << "]" << std::endl;
    std::stringstream blank;
    blank << "   ";
    w = "kept";
    blank >> w;
    std::cout << (blank ? 1 : 0) << " [" << w << "]" << std::endl;
    std::stringstream wide_in;
    wide_in << "abcdefgh ij";
    wide_in >> std::setw(3) >> w;
    std::cout << w;
    wide_in >> w;
    std::cout << " " << w << std::endl;
    std::stringstream bits_in;
    bits_in << "  1011 0001x 111111111111 2 1";
    std::bitset<6> ba;
    std::bitset<4> bb;
    bits_in >> ba;
    std::cout << ba << " " << ba.count() << std::endl;
    bits_in >> bb;
    std::cout << bb;
    char after;
    bits_in >> after;
    std::cout << after;
    bits_in >> bb;
    std::cout << " " << bb;
    bits_in >> bb;
    std::cout << " " << bb;
    bits_in >> wide;
    std::cout << " " << wide << std::endl;
    ba.set(5);
    if (!(bits_in >> ba)) std::cout << "no bits: " << ba << " " << (bits_in ? 1 : 0) << std::endl;
    std::stringstream out;
    out << s << "/" << v << "/" << b;
    std::cout << out.str() << std::endl;
    std::stringstream one;
    one << "only\n";
    int k = 0;
    while (std::getline(one, w)) k++;
    std::cout << k << " [" << w << "]" << std::endl;
    std::unique_ptr<int> up = std::make_unique<int>(5);
    std::shared_ptr<int> sp = std::make_shared<int>(6);
    std::stringstream a1, a2, a3, a4;
    a1 << up;
    a2 << (void *)up.get();
    a3 << sp;
    a4 << (void *)sp.get();
    std::string t1 = a1.str(), t2 = a2.str(), t3 = a3.str(), t4 = a4.str();
    std::cout << (t1 == t2 ? 1 : 0) << (t3 == t4 ? 1 : 0) << (t1 == t3 ? 1 : 0) << std::endl;

    char path[64];
    std::snprintf(path, sizeof path, "/tmp/ccllib_textstreams_twin_%d.txt", (int)getpid());
    std::fstream f;
    f.open(path, std::ios::out);
    f << s << " " << v << std::endl << b << std::endl << "third line here" << std::endl;
    f.close();
    f.open(path, std::ios::in);
    std::string x;
    f >> x;
    std::cout << x;
    f >> x;
    std::cout << " " << x;
    f >> x;
    std::cout << " " << x << std::endl;
    std::getline(f, x);
    std::cout << "[" << x << "]";
    std::getline(f, x);
    std::cout << "[" << x << "]" << std::endl;
    if (f) std::cout << "open and good" << std::endl;
    if (!(f >> x)) std::cout << "no more: [" << x << "]" << std::endl;
    std::cout << (f ? 1 : 0) << (f.eof() ? 1 : 0) << std::endl;
    f.close();
    std::remove(path);
    return 0;
}
