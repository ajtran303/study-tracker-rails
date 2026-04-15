# Create user
user = User.create!(
  name: "sevn",
  email: "sevn@study.local",
  password: "devpassword123"
)
puts "Created user: #{user.email}"

# Courses
cist1001 = user.courses.create!(
  code: "CIST 1001",
  title: "Computer Concepts",
  instructor: "Dr. Rodriguez",
  term: "Fall 2026",
  color: "#6366f1"
)

cist1122 = user.courses.create!(
  code: "CIST 1122",
  title: "Hardware Install & Maintenance",
  instructor: "Prof. Chen",
  term: "Fall 2026",
  color: "#f59e0b"
)

cist2001 = user.courses.create!(
  code: "CIST 2001",
  title: "Data Structures",
  instructor: "Dr. Patel",
  term: "Fall 2026",
  color: "#10b981"
)

puts "Created #{user.courses.count} courses"

# Topics
noon = ->(date) { TimezoneService.to_noon_utc(date) }

t1_1 = cist1001.topics.create!(title: "Introduction to Computers", chapter: "1", assigned_date: noon.(Date.new(2026, 8, 24)), status: :done)
t1_2 = cist1001.topics.create!(title: "Hardware Fundamentals", chapter: "2", assigned_date: noon.(Date.new(2026, 8, 31)), status: :done)
t1_3 = cist1001.topics.create!(title: "Software Overview", chapter: "3", assigned_date: noon.(Date.new(2026, 9, 7)), status: :started)
t1_4 = cist1001.topics.create!(title: "Operating Systems", chapter: "4", assigned_date: noon.(Date.new(2026, 9, 14)), status: :not_started)
t1_5 = cist1001.topics.create!(title: "Networking Basics", chapter: "5", assigned_date: noon.(Date.new(2026, 9, 21)), status: :not_started)
t1_6 = cist1001.topics.create!(title: "Internet & Web", chapter: "6", assigned_date: noon.(Date.new(2026, 9, 28)), status: :not_started)
t1_7 = cist1001.topics.create!(title: "Security Fundamentals", chapter: "7", assigned_date: noon.(Date.new(2026, 10, 5)), status: :not_started)

t2_1 = cist1122.topics.create!(title: "PC Components", chapter: "1", assigned_date: noon.(Date.new(2026, 8, 25)), status: :done)
t2_2 = cist1122.topics.create!(title: "Motherboards & CPUs", chapter: "2", assigned_date: noon.(Date.new(2026, 9, 1)), status: :done)
t2_3 = cist1122.topics.create!(title: "Memory & Storage", chapter: "3", assigned_date: noon.(Date.new(2026, 9, 8)), status: :started)
t2_4 = cist1122.topics.create!(title: "Power Supplies", chapter: "4", assigned_date: noon.(Date.new(2026, 9, 15)), status: :not_started)
t2_5 = cist1122.topics.create!(title: "Display Technologies", chapter: "5", assigned_date: noon.(Date.new(2026, 9, 22)), status: :not_started)

t3_1 = cist2001.topics.create!(title: "Arrays & Linked Lists", chapter: "1", assigned_date: noon.(Date.new(2026, 8, 26)), status: :done)
t3_2 = cist2001.topics.create!(title: "Stacks & Queues", chapter: "2", assigned_date: noon.(Date.new(2026, 9, 2)), status: :started)
t3_3 = cist2001.topics.create!(title: "Trees — Binary Trees", chapter: "3.1", assigned_date: noon.(Date.new(2026, 9, 9)), status: :not_started)
t3_4 = cist2001.topics.create!(title: "Trees — AVL & Red-Black", chapter: "3.2", assigned_date: noon.(Date.new(2026, 9, 16)), status: :not_started)
t3_5 = cist2001.topics.create!(title: "Hash Tables", chapter: "4", assigned_date: noon.(Date.new(2026, 9, 23)), status: :not_started)
t3_6 = cist2001.topics.create!(title: "Graphs", chapter: "5", assigned_date: noon.(Date.new(2026, 9, 30)), status: :not_started)

puts "Created #{Topic.count} topics"

# Assignments
cist1001.assignments.create!(title: "Lab 1: Computer Setup", assignment_type: :lab, due_date: noon.(Date.new(2026, 8, 28)), status: :done)
cist1001.assignments.create!(title: "Lab 2: Hardware ID", assignment_type: :lab, due_date: noon.(Date.new(2026, 9, 4)), status: :done)
cist1001.assignments.create!(title: "Discussion: Favorite OS", assignment_type: :discussion, due_date: noon.(Date.new(2026, 9, 10)), status: :pending)
cist1001.assignments.create!(title: "Project: Build a Website", assignment_type: :project, due_date: noon.(Date.new(2026, 10, 15)), status: :pending)
cist1001.assignments.create!(title: "Homework: Ch 5 Review", assignment_type: :homework, due_date: noon.(Date.new(2026, 9, 25)), status: :pending)

cist1122.assignments.create!(title: "Lab 1: Disassemble PC", assignment_type: :lab, due_date: noon.(Date.new(2026, 8, 29)), status: :done)
cist1122.assignments.create!(title: "Lab 2: Install RAM", assignment_type: :lab, due_date: noon.(Date.new(2026, 9, 5)), status: :done)
cist1122.assignments.create!(title: "Lab 3: Replace PSU", assignment_type: :lab, due_date: noon.(Date.new(2026, 9, 19)), status: :pending)
cist1122.assignments.create!(title: "Project: PC Build", assignment_type: :project, due_date: noon.(Date.new(2026, 10, 20)), status: :pending)

cist2001.assignments.create!(title: "Homework: Array Operations", assignment_type: :homework, due_date: noon.(Date.new(2026, 9, 3)), status: :done)
cist2001.assignments.create!(title: "Homework: Stack Implementation", assignment_type: :homework, due_date: noon.(Date.new(2026, 9, 10)), status: :pending)
cist2001.assignments.create!(title: "Project: BST Visualizer", assignment_type: :project, due_date: noon.(Date.new(2026, 10, 1)), status: :pending)

puts "Created #{Assignment.count} assignments"

# Exams
e1_1 = cist1001.exams.create!(title: "Quiz 1: Chapters 1-2", exam_type: :quiz, due_date: noon.(Date.new(2026, 9, 5)), status: :completed)
e1_2 = cist1001.exams.create!(title: "Quiz 2: Chapters 3-4", exam_type: :quiz, due_date: noon.(Date.new(2026, 9, 19)), status: :upcoming)
e1_3 = cist1001.exams.create!(title: "Midterm", exam_type: :midterm, due_date: noon.(Date.new(2026, 10, 10)), status: :upcoming)
e1_4 = cist1001.exams.create!(title: "Final Exam", exam_type: :final, due_date: noon.(Date.new(2026, 12, 10)), status: :upcoming)

e2_1 = cist1122.exams.create!(title: "Quiz 1: Components", exam_type: :quiz, due_date: noon.(Date.new(2026, 9, 8)), status: :completed)
e2_2 = cist1122.exams.create!(title: "Midterm Practical", exam_type: :midterm, due_date: noon.(Date.new(2026, 10, 5)), status: :upcoming)
e2_3 = cist1122.exams.create!(title: "Final Practical", exam_type: :final, due_date: noon.(Date.new(2026, 12, 12)), status: :upcoming)

e3_1 = cist2001.exams.create!(title: "Quiz 1: Arrays & Lists", exam_type: :quiz, due_date: noon.(Date.new(2026, 9, 9)), status: :completed)
e3_2 = cist2001.exams.create!(title: "Midterm: Ch 1-4", exam_type: :midterm, due_date: noon.(Date.new(2026, 10, 7)), status: :upcoming)
e3_3 = cist2001.exams.create!(title: "Final Exam", exam_type: :final, due_date: noon.(Date.new(2026, 12, 15)), status: :upcoming)

# Exam-topic links
ExamTopic.create!(exam: e1_1, topic: t1_1)
ExamTopic.create!(exam: e1_1, topic: t1_2)
ExamTopic.create!(exam: e1_2, topic: t1_3)
ExamTopic.create!(exam: e1_2, topic: t1_4)
ExamTopic.create!(exam: e1_3, topic: t1_1)
ExamTopic.create!(exam: e1_3, topic: t1_2)
ExamTopic.create!(exam: e1_3, topic: t1_3)
ExamTopic.create!(exam: e1_3, topic: t1_4)
ExamTopic.create!(exam: e1_4, topic: t1_5)
ExamTopic.create!(exam: e1_4, topic: t1_6)
ExamTopic.create!(exam: e1_4, topic: t1_7)

ExamTopic.create!(exam: e2_1, topic: t2_1)
ExamTopic.create!(exam: e2_2, topic: t2_1)
ExamTopic.create!(exam: e2_2, topic: t2_2)
ExamTopic.create!(exam: e2_2, topic: t2_3)
ExamTopic.create!(exam: e2_3, topic: t2_4)
ExamTopic.create!(exam: e2_3, topic: t2_5)

ExamTopic.create!(exam: e3_1, topic: t3_1)
ExamTopic.create!(exam: e3_2, topic: t3_1)
ExamTopic.create!(exam: e3_2, topic: t3_2)
ExamTopic.create!(exam: e3_2, topic: t3_3)
ExamTopic.create!(exam: e3_2, topic: t3_4)
ExamTopic.create!(exam: e3_3, topic: t3_5)
ExamTopic.create!(exam: e3_3, topic: t3_6)

puts "Created #{Exam.count} exams with #{ExamTopic.count} topic links"

# Flashcards
[
  [t1_3, [
    ["What is system software?", "Software designed to operate computer hardware and provide a platform for running application software."],
    ["What is application software?", "Programs designed for end users to perform specific tasks like word processing, web browsing, etc."],
    ["Name 3 types of programming languages.", "Machine language, assembly language, and high-level languages (e.g., Python, Java, C++)."],
    ["What is an IDE?", "Integrated Development Environment — a software application that provides tools for software development (editor, compiler, debugger)."],
  ]],
  [t1_4, [
    ["What is an operating system?", "System software that manages hardware, software resources, and provides services for computer programs."],
    ["Name 3 functions of an OS.", "Process management, memory management, and file system management."],
    ["What is multitasking?", "The ability of an OS to execute multiple tasks (processes) concurrently."],
  ]],
  [t2_3, [
    ["What is RAM?", "Random Access Memory — volatile memory that stores data and instructions currently being used by the CPU."],
    ["What is the difference between HDD and SSD?", "HDD uses spinning magnetic platters; SSD uses flash memory chips. SSDs are faster, more durable, but more expensive per GB."],
    ["What is DRAM vs SRAM?", "DRAM needs periodic refreshing and is slower/cheaper (used for main memory). SRAM doesn't need refreshing, is faster/more expensive (used for cache)."],
  ]],
  [t3_2, [
    ["What is a stack?", "A LIFO (Last In, First Out) data structure. Elements are added and removed from the same end (top)."],
    ["What is a queue?", "A FIFO (First In, First Out) data structure. Elements are added at the rear and removed from the front."],
    ["Name 2 applications of stacks.", "Function call management (call stack), undo operations, expression evaluation, backtracking algorithms."],
    ["What is the time complexity of push/pop on a stack?", "O(1) — constant time for both operations."],
    ["What is a deque?", "Double-ended queue — elements can be added or removed from both ends."],
  ]],
  [t3_3, [
    ["What is a binary tree?", "A tree data structure where each node has at most two children (left and right)."],
    ["What is a BST?", "Binary Search Tree — a binary tree where left child < parent < right child for all nodes."],
    ["What are the 3 depth-first traversal orders?", "In-order (left, root, right), Pre-order (root, left, right), Post-order (left, right, root)."],
  ]],
  [t3_4, [
    ["What is an AVL tree?", "A self-balancing BST where the height difference between left and right subtrees is at most 1 for every node."],
    ["What is a Red-Black tree?", "A self-balancing BST with color properties: each node is red or black, root is black, red nodes can't have red children, all paths have equal black nodes."],
    ["What is the time complexity of search in a balanced BST?", "O(log n)"],
  ]],
].each do |topic, cards|
  cards.each do |front, back|
    topic.flashcards.create!(front: front, back: back)
  end
end

puts "Created #{Flashcard.count} flashcards"

# Study sessions (last 14 days, continuous streak)
sessions_data = [
  { course: cist1001, minutes: 45, days_ago: 13 },
  { course: cist2001, minutes: 60, days_ago: 12 },
  { course: cist1122, minutes: 30, days_ago: 11 },
  { course: cist1001, minutes: 90, days_ago: 10 },
  { course: cist2001, minutes: 40, days_ago: 9 },
  { course: nil,       minutes: 20, days_ago: 8 },
  { course: cist1122, minutes: 55, days_ago: 7 },
  { course: cist1001, minutes: 35, days_ago: 6 },
  { course: cist2001, minutes: 70, days_ago: 5 },
  { course: cist1001, minutes: 50, days_ago: 4 },
  { course: cist1122, minutes: 40, days_ago: 3 },
  { course: cist2001, minutes: 65, days_ago: 2 },
  { course: cist1001, minutes: 45, days_ago: 1 },
  { course: cist2001, minutes: 30, days_ago: 0 },
]

sessions_data.each do |data|
  started = data[:days_ago].days.ago.change(hour: 14, min: 0)
  user.study_sessions.create!(
    course: data[:course],
    started_at: started,
    ended_at: started + data[:minutes].minutes,
    duration_minutes: data[:minutes],
    notes: data[:course] ? "Studied #{data[:course].title}" : "General review"
  )
end

puts "Created #{StudySession.count} study sessions"
puts ""
puts "Seed complete!"
puts "Login: sevn@study.local / devpassword123"
