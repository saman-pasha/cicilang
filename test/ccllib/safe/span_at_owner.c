/* refused: a span sees elements that it does not own, and at, front and back would copy one that owns out of it -- it
   is read in place, s[i] (1.6.143) */
#include <span.pl>
#include <vector.pl>
#include <string.pl>
int main(void) {
    string a = "alpha-of-the-long-name";
    vector<string> v = [a];
    span<string> s = v;
    string x = at(s, 0);
    return (int)len(x);
}
