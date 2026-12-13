==============================================================
BASH ONE-LINER STUDY GUIDE (awk + syslog.log)
OPEN-NOTES VERSION: use this DURING the exam
==============================================================
Sources: Practice sheet + Answer Key. The final is likely a
variation of the five practice problems (Section 7), so find
the closest one, copy it, and change the numbers/filters.

TABLE OF CONTENTS
  0. 60-SECOND EXAM WORKFLOW
  1. WORDING -> WHAT TO DO (lookup table)
  2. FIELD MAP (memorize / look up)
  3. COPY-PASTE TEMPLATES (fill in the blanks)
  4. LIVE DEBUGGING COMMANDS
  5. TROUBLESHOOTING (symptom -> fix)
  6. AWK + PIPELINE REFERENCE
  7. THE FIVE PRACTICE PROBLEMS + ANSWERS
  8. READY-MADE VARIATIONS
  9. CROSS-CHECKING YOUR ANSWER
 10. COMMON MISTAKES CHECKLIST


--------------------------------------------------------------
0. 60-SECOND EXAM WORKFLOW
--------------------------------------------------------------
1. cd to the folder with syslog.log
2. Preview:                head -n 5 syslog.log
3. Look at the REAL kind of line the question asks about:
      grep -m1 "Failed password for root" syslog.log
      grep -m1 "Failed password for invalid user" syslog.log
4. Number the fields (Section 4, command A) so you KNOW
   which $N you need.
5. Find the closest practice problem (Section 1 / 7).
6. Copy it into the terminal, change filters / numbers.
7. Test with | head first, then remove head.
8. Compare with any expected count given in the question.
9. Re-read the question: inclusive? which columns? what order?
   highest first? both root and invalid user?


--------------------------------------------------------------
1. WORDING -> WHAT TO DO (LOOKUP TABLE)
--------------------------------------------------------------
QUESTION SAYS...                       DO THIS
-------------------------------------  ---------------------------
"count" / "how many"                   pipe to  | wc -l
"all log entries from HH to HH"        split($3...) hour range (#1)
"time range / between times"           split or string compare on $3
"begin with Failed password for root"  $6,$7,$8,$9 == Failed,
                                       password, for, root
"for invalid user"                     $9=="invalid" && $10=="user"
"Failed password for" (no root/        stop at $8 == "for"
   invalid mentioned = BOTH kinds)     (do NOT test $9)
"source IP"                            field after word "from"
"source port"                          field after word "port"
"use a loop" / "locate from"           for(i=...;i<NF;i++) if($i=="from")
"print one per matching line,          no uniq, no sort; just print
   including repeats"
"unique" / "distinct"                  | sort -u   (or sort | uniq)
"rank" / "most frequent" / "top N"     | sort | uniq -c | sort -nr
                                         | head -n N
"count followed by address"            that's uniq -c's default
                                       output (count, then value)
"highest first"                        sort -nr
"lowest first"                         sort -n
"inclusive" / "through"                >= and <=  (NOT > and <)
"print the time, IP, port in order"    print $3, <ip>, <port>
"from X through Y" (numbers)           >= X && <= Y
"print the complete line"              print $0   (or just  1  / omit)
"stop scanning once found"             break
"store the field in a variable"        port = $(i+3) + 0


--------------------------------------------------------------
2. FIELD MAP
--------------------------------------------------------------
Generic:   $1=Month $2=Day $3=Time $4=Host $5=Process
           $6= first word of message
           $0=whole line   NF=#fields   $NF=last field

ROOT FAILED LOGIN (fixed layout)
   $6 Failed | $7 password | $8 for | $9 root | $10 from
   $11 = IP  | $12 port    | $13 = PORT NUMBER

INVALID USER FAILED LOGIN (2 extra words: "invalid user")
   $6 Failed | $7 password | $8 for | $9 invalid | $10 user
   $11 = USERNAME | $12 from | $13 = IP | $14 port | $15 = PORT

CMD (cron) LINES
   $7 CMD | $8 = command token like (/usr/lib64/sa/sa1

RULE OF THUMB:
   Root only        -> hard-coded $11 / $13 is fine.
   Invalid only     -> $13 = IP, $15 = port.
   BOTH kinds       -> use a LOOP (positions differ).
   (Confirm with Section 4A; don't trust memory blindly.)

LOOP LOOKUP:  IP   = $(i+1) after "from"
              port = $(i+1) after "port"
              user = $(i+1) after "user"
              From "from": port number = $(i+3)  [from IP port N]


--------------------------------------------------------------
3. COPY-PASTE TEMPLATES (replace the CAPITALIZED parts)
--------------------------------------------------------------
Always type/paste with STRAIGHT quotes ' and ".

T1. FILTER + PRINT FIXED FIELDS (root, fixed layout)
awk '$6=="Failed" && $7=="password" && $8=="for" && $9=="root" && $13>=LOW && $13<=HIGH {print $3, $11, $13}' syslog.log

T2. FILTER + LOOP FOR "from" (get IP)  [BOTH kinds]
awk '$6=="Failed" && $7=="password" && $8=="for" {for(i=10;i<NF;i++) if($i=="from"){print $(i+1); break}}' syslog.log

T3. SAME BUT INVALID USER ONLY
awk '$6=="Failed" && $7=="password" && $8=="for" && $9=="invalid" && $10=="user" {for(i=12;i<NF;i++) if($i=="from"){print $(i+1); break}}' syslog.log

T4. LOOP + NUMERIC RANGE ON A VALUE FOUND BY LOOP
awk '$6=="Failed" && $7=="password" && $8=="for" {for(i=10;i<NF;i++) if($i=="from" && $(i+2)=="port"){port=$(i+3)+0; if(port>=LOW && port<=HIGH) print $3, port; break}}' syslog.log

T5. HOUR RANGE COUNT
awk '{split($3,clock,":"); hour=clock[1]+0; if(hour>=START && hour<=END) print $0}' syslog.log | wc -l

T6. TOP-N RANKING (append to any extractor that prints one value per line)
   ... syslog.log | sort | uniq -c | sort -nr | head -n N

T7. COUNT THE RESULT OF ANY EXTRACTOR
   ... syslog.log | wc -l

T8. DISTINCT VALUES
   ... syslog.log | sort -u            (list unique)
   ... syslog.log | sort -u | wc -l    (how many unique)

T9. WHAT FOLLOWS ANY KEYWORD (generic loop)
awk '{for(i=1;i<NF;i++) if($i=="KEYWORD"){print $(i+1); break}}' syslog.log


--------------------------------------------------------------
4. LIVE DEBUGGING COMMANDS
--------------------------------------------------------------
A. NUMBER EVERY FIELD OF A SAMPLE LINE (most useful trick!)
   grep -m1 "Failed password for root" syslog.log | awk '{for(i=1;i<=NF;i++) print i": "$i}'
   grep -m1 "Failed password for invalid user" syslog.log | awk '{for(i=1;i<=NF;i++) print i": "$i}'

B. SEE THE FIRST FEW LINES YOUR COMMAND OUTPUTS
   <your command> | head
   (e.g. awk '...' syslog.log | head)

C. SEE THE FIRST LINE OF OUTPUT ONLY, TO COMPARE TO THE KEY
   <your command> | head -n 1

D. COUNT ROWS OF OUTPUT TO COMPARE TO "expected N rows"
   <your command> | wc -l

E. SEE HOW MANY FIELDS LINES HAVE (are layouts consistent?)
   grep "Failed password for root" syslog.log | awk '{print NF}' | sort | uniq -c
   grep "Failed password for invalid user" syslog.log | awk '{print NF}' | sort | uniq -c

F. SEE WHICH KINDS OF "Failed password for" EXIST
   awk '$6=="Failed" && $7=="password" && $8=="for" {print $9}' syslog.log | sort | uniq -c | sort -nr | head
   (shows root vs invalid vs any real usernames)

G. SEE WHAT WORDS APPEAR IN FIELD 6 (message types in the log)
   awk '{print $6}' syslog.log | sort | uniq -c | sort -nr | head

H. BUILD A PIPELINE ONE STAGE AT A TIME
   awk '...' syslog.log | head
   awk '...' syslog.log | sort | head
   awk '...' syslog.log | sort | uniq -c | head
   awk '...' syslog.log | sort | uniq -c | sort -nr | head -n 5

I. PRINT LINE NUMBER + FIELD (spot-check a specific line)
   awk 'NR<=5 {print NR, $3, $9}' syslog.log     (NR = line number)

J. PRINT FIELD COUNT + LINE FOR LINES THAT DON'T FIT YOUR ASSUMPTION
   awk '$6=="Failed" && $9=="root" && $10!="from"' syslog.log | head


--------------------------------------------------------------
5. TROUBLESHOOTING (SYMPTOM -> FIX)
--------------------------------------------------------------
SYMPTOM                                FIX
-------------------------------------  ---------------------------
No output at all                       Wrong field number or wrong
                                       word. Run 4A. Check spelling
                                       and case ("Failed" not "failed").
Terminal shows  >  and hangs           Unclosed quote. Press Ctrl+C,
                                       retype with matching ' ... '.
"syntax error" from awk                Count { and }, check commas
                                       and && usage; check quotes
                                       are straight, not curly.
Output includes extra/blank values     Missing break, or condition
                                       too loose. Add break / filter.
Count too HIGH                         Included both root + invalid
                                       when only one was asked, or
                                       the filter is too loose.
Count too LOW                          Used > / < not >= / <=; used
                                       $9=="root" but need both kinds;
                                       or i<NF cut off the target.
Port/IP prints wrong thing             Field offset wrong. $(i+1) is
                                       next field; port after "from"
                                       is $(i+3).
Counts all show 1 in uniq -c           Forgot  sort  before uniq -c, or
                                       printed whole lines (unique).
Ranking in wrong order                 Need  sort -nr  (n=numeric,
                                       r=reverse). Not plain sort.
Ranking sorts "10" before "9"          Used sort without -n.
Number comparison acting weird         Force number: port = $13 + 0
Hour "01" not matching                 Use clock[1] + 0
Pasted command fails mysteriously      Curly quotes or line wrapped
                                       with a hidden newline. Retype
                                       on ONE line.
"No such file"                         Wrong directory. pwd, ls,
                                       cd to where syslog.log is.
Printed IP has extra characters        Field includes punctuation;
                                       check with 4A. (CMD token
                                       legitimately starts with "(".)
Answer differs from key by a little    Check inclusivity (>= <=), and
                                       whether IPs repeat (don't
                                       uniq unless asked).


--------------------------------------------------------------
6. AWK + PIPELINE REFERENCE
--------------------------------------------------------------
awk 'CONDITION {ACTION}' file     runs once per line
$N field N     $0 whole line     NF fields-per-line    NR line number
$NF last field   $(i+1) next field  (parens required)
==  equals (string or number)    !=  not equal
>= <= > <       numeric compares
&&  AND    ||  OR    !  NOT
print a, b      space between      print a b   (no space)
Variables: just assign.  port = $(i+3) + 0   (+0 forces number)
Arrays: split($3, clock, ":")  -> clock[1], clock[2], clock[3]
Loop:   for (i = START; i < NF; i++) if (...) {...; break}
        i<NF  : stops before last field (so $(i+1) is safe)
        i<=NF : includes last field (use only if you won't touch i+1)
break   exits the loop for THIS line only; awk goes to next line.
Multiple actions inside {} are separated by ;

Alternate string time compare (works because HH:MM:SS sorts
alphabetically):
   awk '$3 >= "01:00:00" && $3 <= "03:59:59"' syslog.log | wc -l

Pipeline tools:
  wc -l         count lines
  sort          alphabetical    sort -n numeric   sort -nr numeric desc
  sort -u       unique values
  uniq -c       count ADJACENT duplicates (sort first!)
  head -n N     first N lines   tail -n N  last N lines
  grep -c TEXT file   count matching lines
  man awk / man sort / man uniq    built-in help


--------------------------------------------------------------
7. THE FIVE PRACTICE PROBLEMS + ANSWERS
--------------------------------------------------------------
[1] Count entries 01:00:00 through 03:59:59 (hours 1-3)
awk '{split($3, clock, ":"); hour = clock[1] + 0; if (hour >= 1 && hour <= 3) print $0}' syslog.log | wc -l
    Expected: 6,547

[2] Failed root logins, port 20000-30000 inclusive.
    Print time, IP, port.
awk '$6 == "Failed" && $7 == "password" && $8 == "for" && $9 == "root" && $13 >= 20000 && $13 <= 30000 {print $3, $11, $13}' syslog.log
    Expected: 2,120 rows. First: 00:00:01 218.25.208.92 20924

[3] IPs from "Failed password for invalid user" lines (loop on
    "from", keep repeats)
awk '$6 == "Failed" && $7 == "password" && $8 == "for" && $9 == "invalid" && $10 == "user" {for (i = 12; i < NF; i++) if ($i == "from") {print $(i+1); break}}' syslog.log
    Expected: 242 rows. First: 185.110.132.54

[4] Top 5 source IPs across ALL "Failed password for" lines
awk '$6 == "Failed" && $7 == "password" && $8 == "for" {for (i = 10; i < NF; i++) if ($i == "from") {print $(i+1); break}}' syslog.log | sort | uniq -c | sort -nr | head -n 5
    Expected:
      6749 182.100.67.59
      3379 183.3.202.111
      3085 218.25.208.92
       142 41.223.57.47
        87 195.154.49.74

[5] "Failed password for" lines, port 30000-40000 inclusive,
    using a loop. Print time and port.
awk '$6 == "Failed" && $7 == "password" && $8 == "for" {for (i = 10; i < NF; i++) if ($i == "from" && $(i+2) == "port") {port = $(i+3) + 0; if (port >= 30000 && port <= 40000) print $3, port; break}}' syslog.log
    Expected: 2,289 rows (2,246 root + 43 invalid-user)

Course example (CMD loop):
head -n 5 syslog.log | awk '{for (i = 1; i < NF; i++) if ($i == "CMD") {print $3, $(i+1); break}}'
    Output:  00:00:01 (/usr/lib64/sa/sa1
             00:00:01 (/bin/systemctl


--------------------------------------------------------------
8. READY-MADE VARIATIONS (just paste and adjust)
--------------------------------------------------------------
V1. Count failed root logins (total)
awk '$6=="Failed" && $7=="password" && $8=="for" && $9=="root"' syslog.log | wc -l

V2. Count failed invalid-user logins (total)
awk '$6=="Failed" && $7=="password" && $8=="for" && $9=="invalid" && $10=="user"' syslog.log | wc -l

V3. Top 10 IPs, root only
awk '$6=="Failed" && $7=="password" && $8=="for" && $9=="root" {for(i=10;i<NF;i++) if($i=="from"){print $(i+1); break}}' syslog.log | sort | uniq -c | sort -nr | head -n 10

V4. Top 5 IPs, invalid user only
(use T3, then:)  | sort | uniq -c | sort -nr | head -n 5

V5. Top 5 usernames tried in invalid-user attempts
awk '$6=="Failed" && $7=="password" && $8=="for" && $9=="invalid" && $10=="user" {print $11}' syslog.log | sort | uniq -c | sort -nr | head -n 5

V6. Top 5 source PORTS
awk '$6=="Failed" && $7=="password" && $8=="for" {for(i=10;i<NF;i++) if($i=="from" && $(i+2)=="port"){print $(i+3); break}}' syslog.log | sort | uniq -c | sort -nr | head -n 5

V7. Count of failed attempts in a time window using hours
(use T5 with different START/END and add the Failed filter:)
awk '$6=="Failed" {split($3,clock,":"); hour=clock[1]+0; if(hour>=START && hour<=END) print $0}' syslog.log | wc -l

V8. Number of UNIQUE source IPs among failed logins
awk '$6=="Failed" && $7=="password" && $8=="for" {for(i=10;i<NF;i++) if($i=="from"){print $(i+1); break}}' syslog.log | sort -u | wc -l

V9. Print time + IP for all failed logins (both kinds)
awk '$6=="Failed" && $7=="password" && $8=="for" {for(i=10;i<NF;i++) if($i=="from"){print $3, $(i+1); break}}' syslog.log

V10. Print time, IP, port for all failed logins in a port range
awk '$6=="Failed" && $7=="password" && $8=="for" {for(i=10;i<NF;i++) if($i=="from" && $(i+2)=="port"){port=$(i+3)+0; if(port>=LOW && port<=HIGH) print $3, $(i+1), port; break}}' syslog.log

V11. Ranking, ascending (least frequent first)
   ... | sort | uniq -c | sort -n | head -n N

V12. Same as #1 but only "Failed" entries -> see V7.

V13. Same as #2 but invalid user instead of root:
awk '$6=="Failed" && $7=="password" && $8=="for" && $9=="invalid" && $10=="user" && $15>=LOW && $15<=HIGH {print $3, $13, $15}' syslog.log

V14. Entries from a specific IP
awk '$0 ~ /218\.25\.208\.92/' syslog.log | wc -l
   (or simpler:  grep -c "218.25.208.92" syslog.log )

V15. Failed logins where the IP appears but you want only
     lines from one hour:  combine split($3...) and Failed filter (V7).

Print order reminder: "time, IP, port in that order" ->
   print $3, IP, PORT


--------------------------------------------------------------
9. CROSS-CHECKING YOUR ANSWER
--------------------------------------------------------------
Quick sanity checks with grep (counts lines containing text):
   grep -c "Failed password for root" syslog.log
   grep -c "Failed password for invalid user" syslog.log
   grep -c "Failed password for" syslog.log
Your awk counts should equal these when you use the same filter
with no range.

Totals relationships:
   (all "Failed password for") = root + invalid user (+ others)
   Check Section 4F to see if "others" exist.

If you are given an expected count/first row:
   - compare with  | wc -l  and  | head -n 1
   - if off, run 4A and verify your field numbers
   - then verify inclusive range operators


--------------------------------------------------------------
10. COMMON MISTAKES CHECKLIST (read before you hit Enter)
--------------------------------------------------------------
[ ] Used == to compare (not =)
[ ] Used $(i+1), with parentheses
[ ] Straight quotes ' " (not curly)
[ ] Braces balanced { }  and parentheses balanced
[ ] File name syslog.log placed right after the awk '...' part
[ ] Pipes come AFTER the file name
[ ] sort BEFORE uniq -c
[ ] sort -nr (not just sort) for highest first
[ ] break inside the loop's if-braces
[ ] >= and <= for "through" / "inclusive"
[ ] Right field numbers for root vs invalid user
[ ] Used a loop when both root AND invalid user are included
[ ] Hour converted with + 0
[ ] Output columns in the order the question asks
[ ] Compared to expected count / first row if given
==============================================================
