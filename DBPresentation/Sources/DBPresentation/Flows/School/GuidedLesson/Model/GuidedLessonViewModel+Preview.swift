//
//  GuidedLessonViewModel+Preview.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

#if DEBUG
extension GuidedLessonViewModel {
    /// A lesson with one section of each kind.
    static var preview: GuidedLessonViewModel {
        GuidedLessonViewModel(
            level: PreviewRepository.guidedLevel,
            guide: PreviewRepository.guide,
            user: .preview,
            router: SchoolRouter(),
            school: AppDependencies.preview.school,
            assessments: AppDependencies.preview.assessment.get
        )
    }
}
#endif
