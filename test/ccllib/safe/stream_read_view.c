/* A STREAM READS INTO A STRING (1.6.130): a view owns no characters, and a read into one is refused by name */
#include <string_view.pl>
#include <iostream.pl>
int main(void) {
    stringstream<> in;
    in << "word";
    string_view v;
    in >> v;
    return 0;
}
