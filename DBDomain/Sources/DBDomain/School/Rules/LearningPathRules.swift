//
//  LearningPathRules.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Levels open one after another: the first one not completed is the current one.
public enum LearningPathRules {
    public static func steps(of course: Course, completed: Set<String>) -> [PathStep] {
        let current = course.levels.first { !completed.contains($0.id) }?.id
        return course.levels.map { level in
            let state: LevelState = if completed.contains(level.id) {
                .completed
            } else if level.id == current {
                .current
            } else {
                .locked
            }
            return PathStep(level: level, state: state)
        }
    }
}
