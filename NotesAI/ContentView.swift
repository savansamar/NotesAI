import SwiftUI
import MarkdownUI


//#if os(iOS)
//import UIKit
//#elseif os(macOS)
//import AppKit
//#endif
//


struct MarkdownExampleView: View {
    let markdownString = """
      ## Try MarkdownUI

      **MarkdownUI** is a native Markdown renderer for SwiftUI
      compatible with the
      [GitHub Flavored Markdown Spec](https://github.github.com/gfm/).
      """

    var body: some View {
//        Markdown(markdownString)
//            .textSelection(.enabled)
//            .markdownTheme(.gitHub)
        
        Markdown {
           """
           ## Using a Markdown Content Builder
           Use Markdown strings or an expressive domain-specific language
           to build the content.
           """
           Heading(.level2) {
             "Try MarkdownUI"
           }
           Paragraph {
             Strong("MarkdownUI")
             " is a native Markdown renderer for SwiftUI"
             " compatible with the "
             InlineLink(
               "GitHub Flavored Markdown Spec",
               destination: URL(string: "https://github.github.com/gfm/")!
             )
             "."
           }
         }
        
        
    }
}



struct ContentView: View {
    @State private var inputText: String = ""
    @State private var generatedNotes: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var isAnimating: Bool = false
    @State private var scrollToTop: Bool = false
    @State private var isScrolledDown: Bool = false

    private let geminiService = GeminiService()

    var body: some View {
        ZStack {
            Color(.systemGray6)
                .ignoresSafeArea()

            ScrollView {
                ScrollViewReader { proxy in
                    VStack(spacing: 32) {
                        NotesCard(
                            inputText: $inputText,
                            isLoading: $isLoading,
                            isAnimating: $isAnimating,
                            errorMessage: errorMessage
                        ) {
                            await generateNotes()
                        }

                        // Generated Notes Card
                        if !generatedNotes.isEmpty {
                            GeneratedNotesCard(content: generatedNotes, isLoading: $isLoading)
                                .id("generatedNotes")
                                .transition(.asymmetric(
                                    insertion: .opacity.animation(.easeInOut.delay(0.3)),
                                    removal: .opacity.animation(.easeInOut)
                                ))
                        }
                    }
                    .id("top")
                    .padding(.vertical, 30)
                    .background(GeometryReader { geometry -> Color in
                        let offset = geometry.frame(in: .named("scroll")).minY
                        if offset < -100 && !isScrolledDown {
                            DispatchQueue.main.async {
                                isScrolledDown = true
                            }
                        } else if offset >= -100 && isScrolledDown {
                            DispatchQueue.main.async {
                                isScrolledDown = false
                            }
                        }
                        return Color.clear
                    })
                    .onChange(of: generatedNotes) {
                        if !generatedNotes.isEmpty {
                            withAnimation {
                                proxy.scrollTo("generatedNotes", anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: scrollToTop) { _, newValue in
                        if newValue {
                            withAnimation {
                                proxy.scrollTo("top", anchor: .top)
                            }
                            scrollToTop = false
                        }
                    }
                }
            }
            .coordinateSpace(name: "scroll")

            if isLoading {
                AnimatedMeshGradient()
                    .mask(
                        RoundedRectangle(cornerRadius: 44, style: .continuous)
                            .stroke(lineWidth: 44)
                            .blur(radius: 22)
                    )
                    .ignoresSafeArea()
            }

            if !generatedNotes.isEmpty && isScrolledDown {
                CircleButton(icon: "arrow.up") {
                    scrollToTop = true
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 20)
            }
        }
    }

    
    // MARK: - Generate Notes
    func generateNotes() {
        guard !inputText.isEmpty else { return }
        generatedNotes = ""
        isLoading = true
        
        Task {
            do {
                // Call GeminiService streaming function
                let stream = geminiService.streamGenerateNotes(from: inputText)
                
                // Append each chunk to generatedNotes in real time
                for try await chunk in stream {
                    await MainActor.run {
                        self.generatedNotes += chunk
                    }
                }
                
            } catch {
                await MainActor.run {
                    generatedNotes = "Error: \(error.localizedDescription)"
                }
            }
            
            await MainActor.run {
                isLoading = false
            }
        }
    }
}


//
//struct ContentView:View {
//
//    @State private var inputText:String = ""
//    @State private var isLoading:Bool = false
//
//    private let openAIService = OpenAIService()
//
//    var body: some View {
//
//        ZStack {
//            Color(UIColor.systemGray6).edgesIgnoringSafeArea(.all)
//
//            VStack(spacing:20){
//
//                Text("Generating Notes")
//                    .font(.title)
//                    .fontWeight(.bold)
//                    .frame(maxWidth: .infinity ,alignment: .leading)
//
//                Text("Transform your thoughts into well-structured notes using artificial intelligence.")
//                    .font(.subheadline)
//                    .foregroundStyle(.secondary)
//                    .frame(maxWidth: .infinity,alignment: .leading)
//
//                TextEditor(text: $inputText)
//                    .frame(height: 200)
//                    .padding()
//                    .background(
//                        RoundedRectangle(cornerRadius: 16)
//                            .stroke(.primary.opacity(0.1) ,lineWidth: 1)
//                    )
//                    .background(
//                        RoundedRectangle(cornerRadius: 16)
//                            .fill(Color(.systemBackground))
//                            .shadow(color: .black.opacity(0.05), radius: 15, x: 0, y: 5)
//                    )
//
//                PrimaryButton(isLoading: isLoading , isDisabled: inputText.isEmpty)
//            }
//            .padding(32)
//            .background(Color(.systemBackground))
//            .cornerRadius(44)
//            .shadow(color: .black.opacity(0.1),radius: 20 , x:0, y:10)
//            .padding()
//        }
//
//    }
//
//}





///// Model representing a single note
//struct Note: Identifiable, Codable {
//    let id = UUID()
//    var title: String
//    var content: String
//    var createdDate: Date
//    var modifiedDate: Date
//    var reminderDate: Date? = nil
//    var color: ColorData = .defaultAccent
//
//    /// Default initializer - used when creating a new note
//    init(title: String = "", content: String = "") {
//        self.title = title
//        self.content = content
//        self.createdDate = Date()
//        self.modifiedDate = Date()
//    }
//}
//
///// Codable representation of a Color
//struct ColorData: Codable, Equatable {
//    var red: Double
//    var green: Double
//    var blue: Double
//    var alpha: Double
//
//    static var defaultAccent: ColorData {
//        ColorData.from(color: .accentColor)
//    }
//
//    static func from(color: Color) -> ColorData {
//        #if os(iOS)
//        let native = UIColor(color)
//        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
//        native.getRed(&r, green: &g, blue: &b, alpha: &a)
//        return ColorData(red: Double(r), green: Double(g), blue: Double(b), alpha: Double(a))
//        #elseif os(macOS)
//        let native = NSColor(color)
//        let sRGB = native.usingColorSpace(.sRGB) ?? native
//        return ColorData(
//            red: Double(sRGB.redComponent),
//            green: Double(sRGB.greenComponent),
//            blue: Double(sRGB.blueComponent),
//            alpha: Double(sRGB.alphaComponent)
//        )
//        #else
//        return ColorData(red: 0, green: 0, blue: 0, alpha: 1)
//        #endif
//    }
//
//    func toColor() -> Color {
//        #if os(iOS)
//        return Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
//        #elseif os(macOS)
//        return Color(NSColor(srgbRed: red, green: green, blue: blue, alpha: alpha))
//        #else
//        return .black
//        #endif
//    }
//}
//
//
//
//
///// ViewModel responsible for managing notes and search functionality
//@MainActor
//class NotesViewModel: ObservableObject {
//    @Published var notes: [Note] = []            // Stores all notes
//    @Published var searchText: String = ""       // Stores current search query
//
//    /// Computed property to return filtered notes based on search
//    var filteredNotes: [Note] {
//        if searchText.isEmpty {
//            return notes.sorted { $0.modifiedDate > $1.modifiedDate }
//        } else {
//            return notes.filter {
//                $0.title.localizedCaseInsensitiveContains(searchText) ||
//                $0.content.localizedCaseInsensitiveContains(searchText)
//            }.sorted { $0.modifiedDate > $1.modifiedDate }
//        }
//    }
//
//    /// Add a new note
//    func add(note: Note) {
//        notes.append(note)
//    }
//
//    /// Update an existing note
//    func update(note: Note) {
//        if let index = notes.firstIndex(where: { $0.id == note.id }) {
//            notes[index] = note
//        }
//    }
//
//    /// Delete notes at provided index set
//    func delete(at offsets: IndexSet) {
//        let notesToDelete = offsets.map { filteredNotes[$0] }
//        notes.removeAll { note in
//            notesToDelete.contains { $0.id == note.id }
//        }
//    }
//
//    /// Delete a single note
//    func delete(note: Note) {
//        notes.removeAll { $0.id == note.id }
//    }
//}
//
//
//
///// Sheet for editing or deleting a note
//struct EditNoteView: View {
//    @Environment(\.dismiss) var dismiss
//    @State private var title: String
//    @State private var content: String
//    @State private var hasReminder: Bool
//    @State private var reminderDate: Date
//    @State private var selectedColor: Color
//
//    let note: Note
//    let onSave: (Note) -> Void
//    let onDelete: () -> Void
//
//    init(note: Note, onSave: @escaping (Note) -> Void, onDelete: @escaping () -> Void) {
//        self.note = note
//        self.onSave = onSave
//        self.onDelete = onDelete
//        _title = State(initialValue: note.title)
//        _content = State(initialValue: note.content)
//        _hasReminder = State(initialValue: note.reminderDate != nil)
//        _reminderDate = State(initialValue: note.reminderDate ?? Date())
//        _selectedColor = State(initialValue: note.color.toColor())
//    }
//
//    var body: some View {
//        NavigationView {
//            Form {
//                TextField("Title", text: $title)
//                TextEditor(text: $content)
//                    .frame(minHeight: 200)
//                Section("Appearance") {
//                    ColorPicker("Color", selection: $selectedColor, supportsOpacity: true)
//                }
//                Section("Reminder") {
//                    Toggle("Enable reminder", isOn: $hasReminder)
//                    if hasReminder {
//                        DatePicker(
//                            "Reminder date",
//                            selection: $reminderDate,
//                            displayedComponents: [.date, .hourAndMinute]
//                        )
//                    }
//                }
//
//            }
//            .navigationTitle("Edit Note")
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") {
//                        dismiss()
//                    }
//                }
//                ToolbarItem(placement: .destructiveAction) {
//                    Button("Delete") {
//                        onDelete()
//                        dismiss()
//                    }
//                }
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save") {
//                        var updatedNote = note
//                        updatedNote.title = title
//                        updatedNote.content = content
//                        updatedNote.modifiedDate = Date()
//                        updatedNote.reminderDate = hasReminder ? reminderDate : nil
//                        updatedNote.color = ColorData.from(color: selectedColor)
//                        onSave(updatedNote)
//                        dismiss()
//                    }
//                    .disabled(title.isEmpty && content.isEmpty)
//                }
//            }
//        }
//    }
//}
//
///// Sheet for adding a new note
//struct AddNoteView: View {
//    @Environment(\.dismiss) var dismiss
//    @State private var title: String = ""
//    @State private var content: String = ""
//    @State private var hasReminder: Bool = false
//    @State private var reminderDate: Date = Date()
//    @State private var selectedColor: Color = .accentColor
//
//    let onSave: (Note) -> Void
//
//    var body: some View {
//        NavigationView {
//            Form {
//                TextField("Title", text: $title)
//                TextEditor(text: $content)
//                    .frame(minHeight: 200)
//                Section("Appearance") {
//                    ColorPicker("Color", selection: $selectedColor, supportsOpacity: true)
//                }
//                Section("Reminder") {
//                    Toggle("Enable reminder", isOn: $hasReminder)
//                    if hasReminder {
//                        DatePicker(
//                            "Reminder date",
//                            selection: $reminderDate,
//                            displayedComponents: [.date, .hourAndMinute]
//                        )
//                    }
//                }
//
//            }
//            .navigationTitle("New Note")
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") {
//                        dismiss()
//                    }
//                }
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save") {
//                        var newNote = Note(title: title, content: content)
//                        newNote.reminderDate = hasReminder ? reminderDate : nil
//                        newNote.color = ColorData.from(color: selectedColor)
//                        onSave(newNote)
//                        dismiss()
//                    }
//                    .disabled(title.isEmpty && content.isEmpty)
//                }
//            }
//        }
//
//    }
//}
//
//
///// Row view for each note in the list
//struct NoteRowView: View {
//    let note: Note
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 4) {
//            Text(note.title.isEmpty ? "Untitled" : note.title)
//                .font(.headline)
//            Text(note.content)
//                .font(.subheadline)
//                .foregroundColor(.secondary)
//                .lineLimit(1)
//        }
//        .padding(.vertical, 4)
//    }
//}
//
//
//
///// View shown when there are no notes
//struct EmptyStateView: View {
//    var body: some View {
//        VStack(spacing: 20) {
//            Image(systemName: "note.text")
//                .font(.system(size: 60))
//                .foregroundColor(.gray)
//
//            Text("No Notes Yet")
//                .font(.title2)
//                .fontWeight(.semibold)
//
//            Text("Tap the + button to create your first note")
//                .foregroundColor(.secondary)
//                .multilineTextAlignment(.center)
//        }
//        .frame(maxWidth: .infinity, maxHeight: .infinity)
//    }
//}
//
///// Main screen displaying all notes
//struct ContentView: View {
//    @StateObject private var viewModel = NotesViewModel()
//    @State private var showingAddNote = false
//    @State private var selectedNote: Note?
//
//    var body: some View {
//        NavigationView {
//            VStack {
//                if viewModel.notes.isEmpty && viewModel.searchText.isEmpty {
//                    // Show empty state if no notes available
//                    EmptyStateView()
//                } else {
//                    // Show list of filtered notes
//                    List {
//                        ForEach(viewModel.filteredNotes) { note in
//                            NoteRowView(note: note)
//                                .contentShape(Rectangle())
//                                .onTapGesture {
//                                    selectedNote = note
//                                }
//                        }
//                        .onDelete(perform: viewModel.delete)
//                    }
//                    .searchable(text: $viewModel.searchText, prompt: "Search notes...")
//                }
//            }
//            .navigationTitle("Notes")
//            #if os(iOS)
//            .navigationBarTitleDisplayMode(.large)
//            #endif
//            #if os(iOS)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button {
//                        showingAddNote = true
//                    } label: {
//                        Image(systemName: "plus")
//                            .font(.title2)
//                    }
//                }
//            }
//            #else
//            .toolbar {
//                ToolbarItem {
//                    Button {
//                        showingAddNote = true
//                    } label: {
//                        Image(systemName: "plus")
//                            .font(.title2)
//                    }
//                }
//            }
//            #endif
//            // Add Note Sheet
//            .sheet(isPresented: $showingAddNote) {
//                AddNoteView { newNote in
//                    viewModel.add(note: newNote)
//                }
//            }
//            // Edit Note Sheet
//            .sheet(item: $selectedNote) { note in
//                EditNoteView(
//                    note: note,
//                    onSave: { updatedNote in
//                        viewModel.update(note: updatedNote)
//                        selectedNote = nil
//                    },
//                    onDelete: {
//                        viewModel.delete(note: note)
//                        selectedNote = nil
//                    }
//                )
//            }
//        }
//    }
//}
//
//
//
//
//
//import SwiftUI
//
//struct Note: Identifiable, Codable {
//    let id = UUID()
//    var title: String
//    var content: String
//    var createdDate: Date
//    var modifiedDate: Date
//
//    init(title: String = "", content: String = "") {
//        self.title = title
//        self.content = content
//        self.createdDate = Date()
//        self.modifiedDate = Date()
//    }
//}
//
//struct ContentView: View {
//    @State private var notes: [Note] = []
//    @State private var showingAddNote = false
//    @State private var selectedNote: Note?
//    @State private var showingNoteDetail = false
//    @State private var searchText = ""
//
//    var filteredNotes: [Note] {
//        if searchText.isEmpty {
//            return notes.sorted { $0.modifiedDate > $1.modifiedDate }
//        } else {
//            return notes.filter {
//                $0.title.localizedCaseInsensitiveContains(searchText) ||
//                $0.content.localizedCaseInsensitiveContains(searchText)
//            }.sorted { $0.modifiedDate > $1.modifiedDate }
//        }
//    }
//
//    var body: some View {
//        NavigationView {
//            VStack {
//                if notes.isEmpty && searchText.isEmpty {
//                    VStack(spacing: 20) {
//                        Image(systemName: "note.text")
//                            .font(.system(size: 60))
//                            .foregroundColor(.gray)
//
//                        Text("No Notes Yet")
//                            .font(.title2)
//                            .fontWeight(.semibold)
//
//                        Text("Tap the + button to create your first note")
//                            .foregroundColor(.secondary)
//                            .multilineTextAlignment(.center)
//                    }
//                    .frame(maxWidth: .infinity, maxHeight: .infinity)
//                } else {
//                    List {
//                        ForEach(filteredNotes) { note in
//                            NoteRowView(note: note)
//                                .contentShape(Rectangle())
//                                .onTapGesture {
//                                    selectedNote = note
////                                    showingNoteDetail = true
//                                }
//                        }
//                        .onDelete(perform: deleteNotes)
//                    }
//                    .searchable(text: $searchText, prompt: "Search notes...")
//                }
//            }
//            .navigationTitle("Notes")
//            .navigationBarTitleDisplayMode(.large)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button(action: {
//                        showingAddNote = true
//                    }) {
//                        Image(systemName: "plus")
//                            .font(.title2)
//                    }
//                }
//            }
//            .sheet(isPresented: $showingAddNote) {
//                AddNoteView { newNote in
//                    notes.append(newNote)
//                }
//            }
//            .sheet(item: $selectedNote) { note in
//                EditNoteView(
//                    note: note,
//                    onSave: { updatedNote in
//                        if let index = notes.firstIndex(where: { $0.id == updatedNote.id }) {
//                            notes[index] = updatedNote
//                        }
//                        selectedNote = nil
//                    },
//                    onDelete: {
//                        notes.removeAll { $0.id == note.id }
//                        selectedNote = nil
//                    }
//                )
//            }
////            .sheet(isPresented: $showingNoteDetail) {
////                if let note = selectedNote {
////                    EditNoteView(
////                        note: note,
////                        onSave: { updatedNote in
////                            if let index = notes.firstIndex(where: { $0.id == updatedNote.id }) {
////                                notes[index] = updatedNote
////                            }
////                            selectedNote = nil
////                        },
////                        onDelete: {
////                            notes.removeAll { $0.id == note.id }
////                            selectedNote = nil
////                        }
////                    )
////                }
////            }
//        }
//    }
//
//    func deleteNotes(offsets: IndexSet) {
//        // MARK: offsets represent lits of visble item
//        let notesToDelete = offsets.map { filteredNotes[$0] }
//        notes.removeAll { note in
//            notesToDelete.contains { $0.id == note.id }
//        }
//    }
//}
//
//struct NoteRowView: View {
//    let note: Note
//
//    private var displayTitle: String {
//        if note.title.isEmpty {
//            return note.content.isEmpty ? "New Note" : String(note.content.prefix(30))
//        }
//        return note.title
//    }
//
//    private var displayContent: String {
//        if note.title.isEmpty {
//            return ""
//        }
//        return String(note.content.prefix(50))
//    }
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 4) {
//            Text(displayTitle)
//                .font(.headline)
//                .lineLimit(1)
//
//            if !displayContent.isEmpty {
//                Text(displayContent)
//                    .font(.body)
//                    .foregroundColor(.secondary)
//                    .lineLimit(2)
//            }
//
//            Text(formatDate(note.modifiedDate))
//                .font(.caption)
//                .foregroundColor(.secondary)
//        }
//        .padding(.vertical, 2)
//    }
//
//    private func formatDate(_ date: Date) -> String {
//        let formatter = RelativeDateTimeFormatter()
//        formatter.unitsStyle = .abbreviated
//        return formatter.localizedString(for: date, relativeTo: Date())
//    }
//}
//
//struct AddNoteView: View {
//    @Environment(\.presentationMode) var presentationMode
//    @State private var title = ""
//    @State private var content = ""
//    @FocusState private var isTitleFocused: Bool
//
//    let onSave: (Note) -> Void
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 0) {
//                TextField("Note Title", text: $title)
//                    .font(.title2)
//                    .fontWeight(.semibold)
//                    .padding()
//                    .focused($isTitleFocused)
//
//                Divider()
//
//                TextEditor(text: $content)
//                    .font(.body)
//                    .padding()
//                    .background(Color(UIColor.systemGroupedBackground))
//            }
//            .navigationTitle("New Note")
//            .navigationBarTitleDisplayMode(.inline)
//            .navigationBarBackButtonHidden(true)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button("Cancel") {
//                        presentationMode.wrappedValue.dismiss()
//                    }
//                }
//
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button("Save") {
//                        let newNote = Note(title: title, content: content)
//                        onSave(newNote)
//                        presentationMode.wrappedValue.dismiss()
//                    }
//                    .fontWeight(.semibold)
//                }
//            }
//        }
//        .onAppear {
//            isTitleFocused = true
//        }
//    }
//}
//
//struct EditNoteView: View {
//    @Environment(\.presentationMode) var presentationMode
//    @State private var title: String
//    @State private var content: String
//    @State private var showingDeleteAlert = false
//
//    let originalNote: Note
//    let onSave: (Note) -> Void
//    let onDelete: () -> Void
//
//    init(note: Note, onSave: @escaping (Note) -> Void, onDelete: @escaping () -> Void = {}) {
//        self.originalNote = note
//        self.onSave = onSave
//        self.onDelete = onDelete
//        self._title = State(initialValue: note.title)
//        self._content = State(initialValue: note.content)
//    }
//
//    var hasChanges: Bool {
//        title != originalNote.title || content != originalNote.content
//    }
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 0) {
//                TextField("Note Title", text: $title)
//                    .font(.title2)
//                    .fontWeight(.semibold)
//                    .padding()
//
//                Divider()
//
//                TextEditor(text: $content)
//                    .font(.body)
//                    .padding()
//                    .background(Color(UIColor.systemGroupedBackground))
//            }
//            .navigationTitle("Edit Note")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button("Cancel") {
//                        presentationMode.wrappedValue.dismiss()
//                    }
//                }
//
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    HStack {
//                        Button(action: {
//                            showingDeleteAlert = true
//                        }) {
//                            Image(systemName: "trash")
//                                .foregroundColor(.red)
//                        }
//
//                        Button("Save") {
//                            var updatedNote = originalNote
//                            updatedNote.title = title
//                            updatedNote.content = content
//                            updatedNote.modifiedDate = Date()
//                            onSave(updatedNote)
//                            presentationMode.wrappedValue.dismiss()
//                        }
//                        .fontWeight(.semibold)
//                        .disabled(!hasChanges)
//                    }
//                }
//            }
//        }
//        .alert("Delete Note", isPresented: $showingDeleteAlert) {
//            Button("Delete", role: .destructive) {
//                onDelete()
//                presentationMode.wrappedValue.dismiss()
//            }
//            Button("Cancel", role: .cancel) { }
//        } message: {
//            Text("Are you sure you want to delete this note? This action cannot be undone.")
//        }
//    }
//}
//



#Preview {
    ContentView()
}
