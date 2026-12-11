#---------------------------------------------------------------------------------------
# Copyright (c) 2001-2026 by Apryse Software Inc. All Rights Reserved.
# Consult LICENSE.txt regarding license information.
#---------------------------------------------------------------------------------------

require '../../../PDFNetC/Lib/PDFNetRuby'
include PDFNetRuby
require '../../LicenseKey/RUBY/LicenseKey'

$stdout.sync = true

# ---------------------------------------------------------------------------------------
# The Barcode Module is an optional PDFNet add-on that can be used to extract
# various types of barcodes from PDF documents.
#
# The Apryse SDK Barcode Module can be downloaded from http://dev.apryse.com/
#
# Barcodes can also be generated, i.e. stamped onto PDF pages as vector graphics,
# with the core SDK alone; that does not need the Barcode Module (see GenerateBarcodes).
# --------------------------------------------------------------------------------------

# Relative path to the folder containing test files.
$input_path =  "../../TestFiles/Barcode/"
$output_path = "../../TestFiles/Output/"

# ---------------------------------------------------------------------------------------
# Barcode generation: stamps barcodes onto a PDF page as vector graphics. This is part of
# the core SDK and does not need the Barcode Module.
# ---------------------------------------------------------------------------------------
def GenerateBarcodes()
	puts "Generating barcodes into barcodes_generated.pdf"

	doc = PDFDoc.new
	page = doc.PageCreate(Rect.new(0, 0, 612, 792))
	doc.PagePushBack(page)

	# A) Default options: a black barcode on a white background, with the quiet zones its type requires, fitted into the rectangle
	Barcode.Stamp(page, Barcode::E_qr, "https://apryse.com", Rect.new(72, 540, 252, 720))
	Barcode.Stamp(page, Barcode::E_code128, "Apryse 128", Rect.new(300, 580, 540, 680))
	Barcode.Stamp(page, Barcode::E_ean13, "7123456789015", Rect.new(72, 360, 288, 480))

	# B) Custom options: a 10 point margin instead of the quiet zones, and custom colors
	options = BarcodeStampOptions.new
	options.SetMargin(10).SetBarcodeColor(ColorPt.new(0, 0, 0.5)).SetBackgroundColor(ColorPt.new(1, 1, 0.8))
	Barcode.Stamp(page, Barcode::E_datamatrix, "Apryse DataMatrix", Rect.new(360, 340, 540, 520), options)

	doc.Save($output_path + "barcodes_generated.pdf", SDFDoc::E_linearized)
	doc.Close
end

def main()
	# The first step in every application using PDFNet is to initialize the 
	# library and set the path to common PDF resources. The library is usually 
	# initialized only once, but calling Initialize() multiple times is also fine.
	PDFNet.Initialize(PDFTronLicense.Key)
	
	# The location of the Barcode Module
	PDFNet.AddResourceSearchPath("../../../PDFNetC/Lib/");

	# Barcode generation, which does not need the Barcode Module
	GenerateBarcodes()
	
	begin  
		if !BarcodeModule.IsModuleAvailable

			puts 'Unable to run BarcodeTest: Apryse SDK Barcode Module not available.'
			puts '---------------------------------------------------------------'
			puts 'The Barcode Module is an optional add-on, available for download'
			puts 'at https://dev.apryse.com/. If you have already downloaded this'
			puts 'module, ensure that the SDK is able to find the required files'
			puts 'using the PDFNet.AddResourceSearchPath() function.'

		else

			# Example 1) Detect and extract all barcodes from a PDF document into a JSON file
			# --------------------------------------------------------------------------------

			puts "Example 1: extracting barcodes from barcodes.pdf to barcodes.json"

			# A) Open the .pdf document
			doc = PDFDoc.new($input_path + "barcodes.pdf")
	
			# B) Detect PDF barcodes with the default options
			BarcodeModule.ExtractBarcodes(doc, $output_path + "barcodes.json")

			doc.Close

			# Example 2) Limit barcode extraction to a range of pages, and retrieve the JSON into a
			# local string variable, which is then written to a file in a separate function call
			# --------------------------------------------------------------------------------

			puts "Example 2: extracting barcodes from pages 1-2 to barcodes_from_pages_1-2.json"

			# A) Open the .pdf document
			doc = PDFDoc.new($input_path + "barcodes.pdf")

			# B) Detect PDF barcodes with custom options
			options = BarcodeOptions.new

			# Convert only the first two pages
			options.SetPages("1-2")

			json = BarcodeModule.ExtractBarcodesAsString(doc, options)

			# C) Save JSON to file
			File.open($output_path + "barcodes_from_pages_1-2.json", 'w') { |file| file.write(json) }

			doc.Close

			# Example 3) Narrow down barcode types and allow the detection of both horizontal
			# and vertical barcodes
			# --------------------------------------------------------------------------------

			puts "Example 3: extracting basic horizontal and vertical barcodes"

			# A) Open the .pdf document
			doc = PDFDoc.new($input_path + "barcodes.pdf")

			# B) Detect only basic 1D barcodes, both horizontal and vertical
			options = BarcodeOptions.new

			# Limit extraction to basic 1D barcode types, such as EAN 13, EAN 8, UPCA, UPCE,
			# Code 3 of 9, Code 128, Code 2 of 5, Code 93, Code 11 and GS1 Databar.
			options.SetBarcodeSearchTypes(BarcodeOptions::E_linear)

			# Search for barcodes oriented horizontally and vertically
			options.SetBarcodeOrientations(
				BarcodeOptions::E_horizontal |
				BarcodeOptions::E_vertical)

			BarcodeModule.ExtractBarcodes(doc, $output_path + "barcodes_1D.json", options)

			doc.Close

		end
	rescue => error
		puts "Unable to extract barcodes, error: " + error.message

	end

	PDFNet.Terminate
	puts "Done."
end

main()
