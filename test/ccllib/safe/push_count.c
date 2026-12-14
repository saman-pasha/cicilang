/* A CALL'S COUNT OF ARGUMENTS (0.288): push takes the vector and a value; a call with a value too many was made with
   no message (push_back until 1.6.138, the owner's short names) */
#include <vector.pl>
int main(void) {
    vector<int> v = [1, 2];
    push(v, 7, 8);
    return 0;
}
