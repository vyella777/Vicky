import SwiftUI

struct ContentView: View {
    @StateObject private var camera = CameraManager()
    @StateObject private var presentation = PresentationManager()

    @State private var showDocumentPicker = false
    @State private var pipPosition = CGPoint(x: UIScreen.main.bounds.width - 120, y: 100)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            slideLayer
            recordingBadge
            pipCamera
            controlBar
        }
        .sheet(isPresented: $showDocumentPicker) {
            DocumentPickerView(manager: presentation)
        }
        .alert("Saved to Photos", isPresented: $camera.showSavedAlert) {
            Button("OK") {}
        } message: {
            Text("Your face recording has been saved to your Photos library.")
        }
        .alert("Error", isPresented: $camera.showErrorAlert) {
            Button("OK") {}
        } message: {
            Text(camera.errorMessage)
        }
        .alert("Camera Access Required", isPresented: $camera.permissionDenied) {
            Button("Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Please allow camera access in Settings to record video.")
        }
        .onAppear { camera.setup() }
    }

    // MARK: - Layers

    @ViewBuilder
    private var slideLayer: some View {
        if presentation.isLoading {
            ProgressView("Loading presentation…")
                .foregroundColor(.white)
        } else if let slide = presentation.currentSlide {
            Image(uiImage: slide)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            emptyState
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.richtext.fill")
                .font(.system(size: 72))
                .foregroundColor(.white.opacity(0.25))
            Text("Import a PDF to start presenting")
                .font(.title3)
                .foregroundColor(.white.opacity(0.4))
        }
    }

    @ViewBuilder
    private var recordingBadge: some View {
        if camera.isRecording {
            VStack {
                HStack {
                    Spacer()
                    Label("REC", systemImage: "circle.fill")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .labelStyle(RecordingLabelStyle())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.55))
                        .clipShape(Capsule())
                        .padding(.trailing, 20)
                        .padding(.top, 16)
                }
                Spacer()
            }
        }
    }

    private var pipCamera: some View {
        CameraPreviewView(cameraManager: camera)
            .frame(width: 200, height: 260)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(camera.isRecording ? Color.red : Color.white.opacity(0.4), lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.5), radius: 10)
            .position(pipPosition)
            .gesture(
                DragGesture()
                    .onChanged { value in pipPosition = value.location }
            )
    }

    private var controlBar: some View {
        VStack {
            Spacer()
            HStack(spacing: 20) {
                importButton
                Divider().frame(height: 30).background(Color.white.opacity(0.3))
                prevButton
                slideCounter
                nextButton
                Divider().frame(height: 30).background(Color.white.opacity(0.3))
                recordButton
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26))
            .padding(.bottom, 24)
        }
    }

    private var importButton: some View {
        Button { showDocumentPicker = true } label: {
            Image(systemName: "doc.badge.plus")
                .font(.title2)
                .foregroundColor(.primary)
        }
    }

    private var prevButton: some View {
        Button { presentation.previous() } label: {
            Image(systemName: "chevron.left")
                .font(.title2)
                .foregroundColor(presentation.currentIndex > 0 ? .primary : .secondary)
        }
        .disabled(presentation.currentIndex == 0)
    }

    private var nextButton: some View {
        Button { presentation.next() } label: {
            Image(systemName: "chevron.right")
                .font(.title2)
                .foregroundColor(
                    presentation.currentIndex < presentation.slideCount - 1 ? .primary : .secondary
                )
        }
        .disabled(presentation.currentIndex >= presentation.slideCount - 1)
    }

    @ViewBuilder
    private var slideCounter: some View {
        if presentation.hasPresentation {
            Text("\(presentation.currentIndex + 1) / \(presentation.slideCount)")
                .font(.callout.monospacedDigit())
                .foregroundColor(.secondary)
                .frame(minWidth: 56)
        }
    }

    private var recordButton: some View {
        Button { camera.toggleRecording() } label: {
            ZStack {
                Circle()
                    .fill(camera.isRecording ? Color.red : Color.white)
                    .frame(width: 60, height: 60)
                    .shadow(color: camera.isRecording ? .red.opacity(0.5) : .clear, radius: 8)
                if camera.isRecording {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.white)
                        .frame(width: 20, height: 20)
                } else {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 42, height: 42)
                }
            }
        }
    }
}

// MARK: - Supporting

private struct RecordingLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 5) {
            configuration.icon
                .foregroundColor(.red)
                .font(.system(size: 8))
            configuration.title
        }
    }
}
