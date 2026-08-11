import SwiftUI

struct GenerationProgressView: View {
    let stage: PipelineService.PipelineStage
    let detail: String
    let progress: Double

    private let stages: [(PipelineService.PipelineStage, String)] = [
        (.searching, "搜索"),
        (.downloadingMetadata, "元数据"),
        (.downloadingVideo, "下载视频"),
        (.extractingFrames, "抽帧"),
        (.scoring, "AI 筛选"),
        (.complete, "完成"),
    ]

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Progress circle
            ZStack {
                Circle()
                    .stroke(Color.secondary.opacity(0.2), lineWidth: 6)
                    .frame(width: 80, height: 80)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 80, height: 80)
                    .animation(.easeInOut, value: progress)

                Text("\(Int(progress * 100))%")
                    .font(.system(size: 18, weight: .bold))
            }

            // Current stage
            VStack(spacing: 8) {
                Text(stage.rawValue)
                    .font(.system(size: 18, weight: .semibold))

                Text(detail)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            // Stage checklist
            VStack(alignment: .leading, spacing: 6) {
                ForEach(stages, id: \.0) { stageItem in
                    stageRow(stageItem.0, label: stageItem.1)
                }
            }
            .padding(.horizontal, 60)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func stageRow(_ s: PipelineService.PipelineStage, label: String) -> some View {
        let currentIndex = stages.firstIndex(where: { $0.0 == stage }) ?? 0
        let myIndex = stages.firstIndex(where: { $0.0 == s }) ?? 0

        let isComplete = myIndex < currentIndex || stage == .complete
        let isCurrent = s == stage && stage != .complete

        return HStack(spacing: 8) {
            if isComplete {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.system(size: 14))
            } else if isCurrent {
                ProgressView()
                    .scaleEffect(0.6)
                    .frame(width: 16, height: 16)
            } else {
                Image(systemName: "circle")
                    .foregroundColor(.secondary.opacity(0.4))
                    .font(.system(size: 14))
            }

            Text(label)
                .font(.system(size: 13))
                .foregroundColor(isComplete || isCurrent ? .primary : .secondary.opacity(0.5))

            Spacer()
        }
    }
}
