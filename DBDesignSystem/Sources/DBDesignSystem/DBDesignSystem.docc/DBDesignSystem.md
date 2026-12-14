# ``DBDesignSystem``

Compose DevBro interfaces from themed SwiftUI components and their configuration models.

## Overview

Use the model that belongs to a component to supply its content and configuration. For example, initialize a ``DBButtonModel`` with a title and a variant, then pass the model and an action to ``DBButton``. A feature can supply its own resource bundle when the text or image belongs to that feature.

Use ``DBTheme`` to resolve semantic colors and typography for the current appearance. Read the theme from SwiftUI’s environment so a component also respects a parent view’s override.

## Topics

### Building an interface

- <doc:CreatingAButton>
- ``DBButton``
- ``DBButtonModel``
- ``DBButtonType``
- ``DBText``
- ``DBTextModel``
- ``DBTextType``
- ``DBImage``
- ``DBImageModel``
- ``DBImageContentMode``
- ``DBBackground``
- ``DBHeaderView``
- ``DBHeaderModel``
- ``DBInput``
- ``DBInputModel``
- ``DBRequirementList``
- ``DBRequirementListModel``
- ``DBGoogleButton``
- ``DBGoogleButtonModel``
- ``DBPlaceholder``
- ``DBPlaceholderModel``
- ``DBPlaceholderImagePlacement``

### Laying out a flow

- ``DBFlowPage``
- ``DBChildView``
- ``DBActionBar``
- ``DBFlowFeedback``
- ``DBFlowFeedbackModel``

### Navigating between sections

- ``DBTabBar``
- ``DBTabBarModel``
- ``DBTab``
- ``DBSectionTab``

### Presenting and selecting cards

- ``DBComplexCard``
- ``DBComplexCardModel``
- ``DBComplexCardAction``
- ``DBCardArtwork``
- ``DBArtworkTint``
- ``DBLearningPath``
- ``DBLearningPathModel``
- ``DBLearningPathNode``
- ``DBBackgroundStyle``
- ``DBBackgroundModifier``
- ``DBAnimatedGradient``
- ``DBCard``
- ``DBCardModel``
- ``DBCardType``
- ``DBCardView``
- ``DBProfileCard``
- ``DBProfileCardModel``
- ``DBButtonCard``
- ``DBButtonCardModel``
- ``DBButtonCardVariant``
- ``DBCheck``
- ``DBCheckModel``
- ``DBCheckState``
- ``DBAnswerOptionCard``
- ``DBAnswerOptionCardModel``
- ``DBAnswerOutcome``
- ``DBArrangeBoard``
- ``DBArrangeBoardModel``
- ``DBArrangeSlot``
- ``DBArrangeBlock``
- ``DBChip``
- ``DBChipModel``
- ``DBCallout``
- ``DBCalloutModel``
- ``DBCalloutType``
- ``DBQuestionCard``
- ``DBQuestionCardModel``
- ``DBQuestionCardPart``
- ``DBCodeVisualizerPart``

### Presenting results

- ``DBScoreCard``
- ``DBScoreCardModel``
- ``DBInsightList``
- ``DBInsightListModel``

### Guiding the user through a screen

- ``DBSpotlightTip``
- ``DBSpotlightTipModel``
- ``DBPopup``
- ``DBPopupModel``

### Presenting messages, code, and loading states

- ``DBChatBubble``
- ``DBChatBubbleAction``
- ``DBChatRole``
- ``DBChatTypingIndicator``
- ``DBChatComposer``
- ``DBChatComposerModel``
- ``CodeVisualizer``
- ``SwiftSyntaxTheme``
- ``DBImageLoader``

### Reserved components

- ``DBProgress``
- ``DBLottie``
- ``DBLottieModel``

### Applying the theme

- ``DBTheme``
- ``DBColor``
- ``DBTypography``
- ``DBSpacing``
- ``DBRadius``
- ``DBSize``
- ``DBGradient``
- ``DBShadow``
