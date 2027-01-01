/* refused: an optional whose value owns compares with no bare value, which the call would take by value and drop
   (1.6.142); it compares with an optional, or with its value in place */
#include <optional.pl>
#include <string.pl>
int main(void) {
    optional<string> o;
    string a = "alpha-of-the-long-name";
    string b = "alpha-of-the-long-name";
    emplace(o, a);
    return o == b;
}
