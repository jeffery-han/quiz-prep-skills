// Render PDF pages to JPGs for citation pop-ups (macOS; needs no poppler/mutool).
// Usage:  swift render-pdf-pages.swift <in.pdf> <out-prefix> [first] [last] [width-px]
//   writes <out-prefix>-pNNN.jpg (NNN = 1-based PDF page index), e.g. quiz-01-pages/lecture-02-p020.jpg
// Respects /Rotate. Do not pipe the output into `head` (SIGPIPE kills the render).
import PDFKit
import AppKit

let a = CommandLine.arguments
guard a.count >= 3, let doc = PDFDocument(url: URL(fileURLWithPath: a[1])) else {
  FileHandle.standardError.write("usage: swift render-pdf-pages.swift in.pdf out-prefix [first] [last] [width]\n".data(using: .utf8)!)
  exit(2)
}
let first = a.count > 3 ? Int(a[3])! : 1
let last = a.count > 4 ? Int(a[4])! : doc.pageCount
let width = a.count > 5 ? CGFloat(Double(a[5])!) : 1400
for n in max(1, first)...min(last, doc.pageCount) {
  let p = doc.page(at: n - 1)!
  var r = p.bounds(for: .mediaBox)
  if p.rotation % 180 != 0 { r = CGRect(x: 0, y: 0, width: r.height, height: r.width) }
  let s = width / r.width
  let img = p.thumbnail(of: NSSize(width: r.width * s, height: r.height * s), for: .mediaBox)
  let jpg = NSBitmapImageRep(data: img.tiffRepresentation!)!.representation(using: .jpeg, properties: [.compressionFactor: 0.7])!
  let out = String(format: "%@-p%03d.jpg", a[2], n)
  try! jpg.write(to: URL(fileURLWithPath: out))
  print(out)
}
