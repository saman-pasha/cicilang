/* The streams over ccllib's own types (1.6.130; CCLLIB.md's phase 1d): `<<' of a string, of a view and of a bitset,
   with the stream's width and fill; to_string of a bitset; `>>' into a string and into a bitset (1.6.132), getline in
   its two forms, and the string that a read leaves where it fails; a stream's truth value. cicilang builds this file
   as C and cicilang++ as C++; textstreams.cpp is its twin over std::, which clang++ builds. The three print
   textstreams.expect. */
#include <stdio.h>
#include <unistd.h>
#include <string.pl>
#include <string_view.pl>
#include <bitset.pl>
#include <memory.pl>
#include <iostream.pl>
#include <iomanip.pl>

int main(void) {
    string s = "hello";
    string_view v = "view";
    bitset<10> b = 37;
    cout << s << " " << v << " " << b << endl;
    setw(cout, 8);
    setfill(cout, '.');
    cout << s << "|" << endl;
    setw(cout, 7);
    cout << v << "|" << endl;
    setw(cout, 12);
    cout << b << "|" << endl;
    setfill(cout, ' ');
    string e;
    string_view ev;
    cout << "[" << e << "][" << ev << "]" << endl;
    string big = "a string that is longer than the fifteen characters of the small form";
    cout << big << endl;
    string t = to_string(b);
    cout << t << " " << size(t) << endl;
    bitset<70> wide;
    set(wide, 69);
    set(wide, 0);
    cout << wide << endl;
    string tw = to_string(wide);
    cout << tw << " " << size(tw) << endl;

    /* a string stream: a word, a line, a line to a character, the lines to the end */
    stringstream<> in;
    in << "alpha beta\ngamma delta;rest of it\n\nlast";
    string w;
    in >> w;
    cout << w << endl;
    getline(in, w);
    cout << "[" << w << "]" << endl;
    getline(in, w, ';');
    cout << "[" << w << "]" << endl;
    int lines = 0;
    while (getline(in, w)) { cout << "<" << w << ">"; lines++; }
    cout << endl << lines << " " << (in ? "good" : "failed") << " [" << w << "]" << endl;

    /* the words of a text, and the string that the failed read leaves */
    stringstream<> words;
    words << "  one two\tthree\n four  ";
    int n = 0;
    while (words >> w) { cout << w << "(" << size(w) << ")"; n++; }
    cout << endl << n << " " << (!words ? 1 : 0) << " [" << w << "]" << endl;
    stringstream<> blank;
    blank << "   ";
    w = "kept";
    blank >> w;
    cout << (blank ? 1 : 0) << " [" << w << "]" << endl;
    stringstream<> wide_in;
    wide_in << "abcdefgh ij";
    setw(wide_in, 3);
    wide_in >> w;
    cout << w;
    wide_in >> w;
    cout << " " << w << endl;
    stringstream<> bits_in;
    bits_in << "  1011 0001x 111111111111 2 1";
    bitset<6> ba;
    bitset<4> bb;
    bits_in >> ba;
    cout << ba << " " << count(ba) << endl;
    bits_in >> bb;
    cout << bb;
    char after;
    bits_in >> after;
    cout << after;
    bits_in >> bb;
    cout << " " << bb;
    bits_in >> bb;
    cout << " " << bb;
    bits_in >> wide;
    cout << " " << wide << endl;
    set(ba, 5);
    if (!(bits_in >> ba)) cout << "no bits: " << ba << " " << (bits_in ? 1 : 0) << endl;
    stringstream<> out;
    out << s << "/" << v << "/" << b;
    cout << str(out) << endl;
    /* a line that ends the text: the next getline takes no character, fails, and leaves the string empty */
    stringstream<> one;
    one << "only\n";
    int k = 0;
    while (getline(one, w)) k++;
    cout << k << " [" << w << "]" << endl;
    /* a unique_ptr and a shared_ptr are written as their pointers are */
    unique_ptr<int> up = make_unique<int>(5);
    shared_ptr<int> sp = make_shared<int>(6);
    stringstream<> a1, a2, a3, a4;
    a1 << up;
    a2 << (void *)get(up);
    a3 << sp;
    a4 << (void *)get(sp);
    string t1 = str(a1), t2 = str(a2), t3 = str(a3), t4 = str(a4);
    cout << (t1 == t2 ? 1 : 0) << (t3 == t4 ? 1 : 0) << (t1 == t3 ? 1 : 0) << endl;

    /* a file: written with the three, read back by words and by lines */
    char path[64];
    snprintf(path, sizeof path, "/tmp/ccllib_textstreams_%d.txt", (int)getpid());
    fstream<char> f;
    open(f, path, "w");
    f << s << " " << v << endl << b << endl << "third line here" << endl;
    close(f);
    open(f, path, "r");
    string x;
    f >> x;
    cout << x;
    f >> x;
    cout << " " << x;
    f >> x;
    cout << " " << x << endl;
    getline(f, x);
    cout << "[" << x << "]";
    getline(f, x);
    cout << "[" << x << "]" << endl;
    if (f) cout << "open and good" << endl;
    if (!(f >> x)) cout << "no more: [" << x << "]" << endl;
    cout << (f ? 1 : 0) << (eof(f) ? 1 : 0) << endl;
    close(f);
    remove(path);
    return 0;
}
