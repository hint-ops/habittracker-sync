import Foundation

struct TimetableImporter {
    static func importFromImage() {
        let courses = [
            Course(name: "哲学 I", code: "PHILO1", location: "614", colorHex: "#4A90D9", schedules: [
                CourseSchedule(dayOfWeek: 2, startTime: "14:45", endTime: "16:15")
            ]),
            Course(name: "数学3A", code: "MATH3A", location: "13", colorHex: "#E67E22", schedules: [
                CourseSchedule(dayOfWeek: 2, startTime: "16:30", endTime: "18:00")
            ]),
            Course(name: "化学A", code: "CHEM-A", location: "J14", colorHex: "#E74C3C", schedules: [
                CourseSchedule(dayOfWeek: 3, startTime: "10:45", endTime: "12:15")
            ]),
            Course(name: "宇宙科学", code: "SPACE", location: "DB203", colorHex: "#3498DB", schedules: [
                CourseSchedule(dayOfWeek: 3, startTime: "13:00", endTime: "14:30")
            ]),
            Course(name: "ドイツ語 1", code: "GERM1", location: "D204", colorHex: "#F1C40F", schedules: [
                CourseSchedule(dayOfWeek: 3, startTime: "16:30", endTime: "18:00")
            ]),
            Course(name: "物理学A", code: "PHYS-A", location: "DB202", colorHex: "#9B59B6", schedules: [
                CourseSchedule(dayOfWeek: 4, startTime: "09:00", endTime: "10:30"),
                CourseSchedule(dayOfWeek: 6, startTime: "09:00", endTime: "10:30")
            ]),
            Course(name: "数学2A", code: "MATH2A", location: "33", colorHex: "#E67E22", schedules: [
                CourseSchedule(dayOfWeek: 4, startTime: "10:45", endTime: "12:15")
            ]),
            Course(name: "理工学概論", code: "ENG-INTRO", location: "613,614", colorHex: "#2ECC71", schedules: [
                CourseSchedule(dayOfWeek: 4, startTime: "13:00", endTime: "14:30")
            ]),
            Course(name: "英語スピーキング 2", code: "ENG-SPEAK2", location: "J433A", colorHex: "#3498DB", schedules: [
                CourseSchedule(dayOfWeek: 4, startTime: "14:45", endTime: "16:15")
            ]),
            Course(name: "経済学 I", code: "ECON1", location: "39", colorHex: "#1ABC9C", schedules: [
                CourseSchedule(dayOfWeek: 5, startTime: "13:00", endTime: "14:30")
            ]),
            Course(name: "倫理学 I", code: "ETHIC1", location: "J21", colorHex: "#E67E22", schedules: [
                CourseSchedule(dayOfWeek: 5, startTime: "14:45", endTime: "16:15")
            ]),
            Course(name: "ドイツ語 2", code: "GERM2", location: "J436A", colorHex: "#F1C40F", schedules: [
                CourseSchedule(dayOfWeek: 5, startTime: "16:30", endTime: "18:00")
            ]),
            Course(name: "情報学基礎", code: "INFO-BASIC", location: "DB202", colorHex: "#27AE60", schedules: [
                CourseSchedule(dayOfWeek: 6, startTime: "10:45", endTime: "12:15")
            ]),
            Course(name: "英語 1", code: "ENG1", location: "331", colorHex: "#3498DB", schedules: [
                CourseSchedule(dayOfWeek: 6, startTime: "13:00", endTime: "14:30")
            ])
        ]
        
        DataService.shared.saveCourses(courses)
        print("Imported \(courses.count) courses from image data.")
    }
}
