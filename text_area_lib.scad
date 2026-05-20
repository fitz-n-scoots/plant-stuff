//////////////////////////////////////////////////////////////////////
// Copyright PrintedRealityDesign 2023
//
// Filename: text_area_lib.scad
//   The text area library provides modules and functions to make text easy to work
//   with in physical space.
// License:
//   https://opensource.org/licenses/MIT
//
//////////////////////////////////////////////////////////////////////

PR_MIN_LETTER_WIDTH = 3.5;
PR_MIN_LETTER_HEIGHT = 7;
PR_STD_FN = 32;


// Variables
// Standard scaling values used to estimate width and height of text
ta_std_text_size = 10; // A good font size selection to get reasonable letter detail
ta_std_estimated_letter_width = 6.5; // The estimated width of a letter at font size==ta_std_text_size
ta_std_estimated_letter_height = 13;
TA_std_letter_height_over_width = ta_std_estimated_letter_height/ta_std_estimated_letter_width;
ta_std_estimated_width_start = 5; // A correction value used to estimate width more accurately

// Default values
ta_default_text_thickness = 0.5;


// Functions
// Text size estimation functions

// Function: TA_estimate_string_width()
// Description:
//   Estimates the width (in mm) of a given string at a given letter width.
// Arguments:
//   es_input_string - The string to estimate the width of.
//   letter_width    - The width of the letters.
function TA_estimate_string_width(
        es_input_string,
        letter_width
        )
    = (len(es_input_string) * ta_std_estimated_letter_width + ta_std_estimated_width_start) * (letter_width/ta_std_estimated_letter_width);

// Function: ta_estimate_min_string_width()
// Description:
//   Estimates the width (in mm) of a given string at minimum letter width.
//   Used to validate design constraints.
// Arguments:
//   es_input_string - The string to estimate the width of.
function ta_estimate_min_string_width(
        es_input_string
        )
    = (len(es_input_string) * ta_std_estimated_letter_width + ta_std_estimated_width_start) * (PR_MIN_LETTER_WIDTH/ta_std_estimated_letter_width);

// Function: TA_estimate_text_block_height()
// Description:
//   Estimates the height of a given text block at a given letter height.
// Arguments:
//   number_of_lines - The number of lines of text to estimate the block height of.
//   letter_height   - How tall the text is.
function TA_estimate_text_block_height(
        number_of_lines,
        letter_height
        )
    = letter_height * number_of_lines;

// Function: ta_estimate_min_text_block_height()
// Description:
//   Estimates the height of a given text block at a given letter height.
// Arguments:
//   number_of_lines - The number of lines of text to estimate the block height of.
function ta_estimate_min_text_block_height(
        number_of_lines
        )
    = PR_MIN_LETTER_HEIGHT * number_of_lines;

// Function: TA_estimate_text_block_width()
// Description:
//   Estimates the width of a given text block at a given text scale.
// Arguments:
//   number_of_lines - The number of lines of text to estimate the block height of.
//   letter_width    - The width of each letter in the text block.
function TA_estimate_text_block_width(
        es_input_string_array,
        letter_width
        )
    = max (concat(
        [
            for(i  = [0 : len(es_input_string_array) - 1])
                TA_estimate_string_width(es_input_string_array[i], letter_width)
        ]
    ));

// Function: ta_estimate_min_text_block_width()
// Description:
//   Estimates the width of a given text block at minimum text scale.
//   Used to validate design constraints.
// Arguments:
//   number_of_lines - The number of lines of text to estimate the block height of.
function ta_estimate_min_text_block_width(
        es_input_string_array
        )
    = max(concat(
        [
            for(i  = [0 : len(es_input_string_array) - 1])
                ta_estimate_min_string_width(es_input_string_array[i])
        ]
    ));


// Modules
// 3D string modules

// Module: TA_solid_string_forced()
// Description:
//   Creates a string of a specified thickness at the default text scale.
//   The [0, 0, 0] point is in the middle of the string in both horizontal dimensions and the center of the Z.
//   The top of the text is facing in the +Y direction and the front of the text is facing +Z.
//   This module is always forced because the caller knows directly whether the letter width exceeds design constraints.
// Arguments:
//   ss_input_string - The string to create.
//   ss_letter_width - The width of an average letter.
//   ss_thickness    - The height of the string off of the z==0 plane.
module TA_solid_string_forced(
        ss_input_string,
        ss_letter_width,
        ss_thickness
        ) {

    scale_factor = ss_letter_width/ta_std_estimated_letter_width;

    scale([scale_factor, scale_factor, 1])
        linear_extrude(height = ss_thickness, $fn = PR_STD_FN, center = true)
            text(text=ss_input_string, size = ta_std_text_size, halign = "center", valign = "center");
}

// Module: TA_solid_text_block_forced()
// Description:
//   Creates a text block of a specified depth at a specified letter width.
//   The [0, 0, 0] point is in the middle of the text block in all three dimensions.
//   The top of the letters is facing in the +Y direction and the front of the text is facing +Z.
//   This module is always forced because the caller knows directly whether the letter width exceeds design constraints.
// Arguments:
//   stb_input_string_array - The strings to create the text block from.
//   stb_letter_width       - The desired width of letters in the text block.
//   stb_thickness          - The size of the text in the Z dimension.
module TA_solid_text_block_forced(
        stb_input_string_array,
        stb_letter_width,
        stb_thickness
        ) {

    scale_factor = stb_letter_width/ta_std_estimated_letter_width;

    scale([scale_factor, scale_factor, 1])
        translate([0, (len(stb_input_string_array) - 1) * ta_std_estimated_letter_height/2, 0])
            for(i = [0 : len(stb_input_string_array) - 1])
                translate([0, ta_std_estimated_letter_height * -i, 0])
                    linear_extrude(height = stb_thickness, $fn = PR_STD_FN, center = true)
                        text(text=stb_input_string_array[i], size = ta_std_text_size, halign = "center", valign = "center");
}

// Module: TA_sized_string()
// Description:
//   Creates a string of a specified depth and size.
//   The [0, 0, 0] point is in the middle of the string in all three dimensions.
//   The top of the letters is facing in the +Y direction and the front of the text is facing +Z.
// Arguments:
//   ss_input_string  - The string to create.
//   ss_approx_length - The approximate length of the string along the X axis.
//   ss_approx_height - The approximate height of the string along the Y axis. Zero means use the same ratio as length.
//   ss_thickness     - The size of the text in the Z dimension.
//   ss_forced        - Whether to allow text to exceed design constraints.
module TA_sized_string(
        ss_input_string,
        ss_approx_length,
        ss_approx_height,
        ss_thickness,
        ss_forced = false
        ) {

    min_string_width = ta_estimate_min_string_width(ss_input_string);

    if (!ss_forced) {
        if (ss_approx_length < min_string_width) {
            PR_log(PR_LOG_ERR, str("Sized string (", ss_input_string, ") has width below minimum."));
            assert(false);
        }
        if (ss_approx_height < PR_MIN_LETTER_HEIGHT) {
            PR_log(PR_LOG_ERR, str("Sized string (", ss_input_string, ") has height below minimum."));
            assert(false);
        }
    }

    this_string_width = TA_estimate_string_width(ss_input_string, ta_std_estimated_letter_width);

    ss_length_scale = ss_approx_length/this_string_width;
    ss_width_scale = (ss_approx_height == 0) ? ss_length_scale : ss_approx_height/ta_std_estimated_letter_height;

    scale([ss_length_scale, ss_width_scale, 1])
        linear_extrude(height = ss_thickness, $fn = PR_STD_FN, center = true)
            text(text=ss_input_string, size = ta_std_text_size, halign = "center", valign = "center");
}

// Module: TA_sized_text_block()
// Description:
//   Creates a multi-line text block at a defined width, height, and thickness.
//   The [0, 0, 0] point is in the middle of the text block in all three dimensions.
//   The top of the letters is facing in the +Y direction and the front of the text is facing +Z.
// Arguments:
//   stb_input_string_array - The strings to create the text block.
//   stb_approx_width       - The approximate width of the text block along the X axis.
//   stb_approx_height      - The approximate height of the text block along the Y axis. Zero means use the same ratio as width.
//   stb_thickness          - The height of the text in the Z dimension.
//   stb_forced             - Whether to allow text to exceed design constraints.
module TA_sized_text_block(
        stb_input_string_array,
        stb_approx_width,
        stb_approx_height,
        stb_thickness,
        stb_forced = false
        ) {

    block_default_height = TA_estimate_text_block_height(len(stb_input_string_array), letter_height = ta_std_estimated_letter_height);
    block_min_height = ta_estimate_min_text_block_height(len(stb_input_string_array));

    // Find the minimum length of the longest string to validate
    min_longest_string_width = max(concat(
        [
            for(i  = [0 : len(stb_input_string_array) - 1])
                ta_estimate_min_string_width(stb_input_string_array[i])
        ]
    ));

    if (!stb_forced) {
        if (stb_approx_width < min_longest_string_width) {
            PR_log(PR_LOG_ERR, str("Sized text block (", stb_input_string_array, ") has width ",  stb_approx_width, " below minimum ", min_longest_string_width, "."));
            assert(false);
        }
        if ((stb_approx_height != 0) && (stb_approx_height < block_min_height)) {
            PR_log(PR_LOG_ERR, str("Sized text block (", stb_input_string_array, ") has height below minimum."));
            assert(false);
        }
    }

    // Find the width of the longest string to determine our width scale factor
    longest_string_width = max(concat(
        [
            for(i  = [0 : len(stb_input_string_array) - 1])
                TA_estimate_string_width(stb_input_string_array[i], ta_std_estimated_letter_width)
        ]
    ));

    stb_width_scale = stb_approx_width/longest_string_width;
    stb_height_scale = (stb_approx_height == 0) ? stb_width_scale : stb_approx_height/block_default_height;

    scale([stb_width_scale, stb_height_scale, 1])
        translate([0, (len(stb_input_string_array) - 1) * ta_std_estimated_letter_height/2, 0])
            for(i = [0 : len(stb_input_string_array) - 1])
                translate([0, ta_std_estimated_letter_height * -i, 0])
                    linear_extrude(height = stb_thickness, $fn = PR_STD_FN, center = true)
                        text(text=stb_input_string_array[i], size = ta_std_text_size, halign = "center", valign = "center");
}

// Module: TA_constrained_text_block()
// Description:
//   Creates a multi-line text block which will be as close as possible to the correct text aspect ratio within constraints.
//   The [0, 0, 0] point is in the middle of the text block in all three dimensions.
//   The top of the letters is facing in the +Y direction and the front of the text is facing +Z.
// Arguments:
//   ctb_input_string_array - The strings to create the text block.
//   ctb_min_width  - The minimum width of the text block along the X axis.
//   ctb_max_width  - The maximum width of the text block along the X axis.
//   ctb_min_height - The maximum height of the text block along the Y axis.
//   ctb_max_height - The maximum height of the text block along the Y axis.
//   ctb_thickness  - The height of the text in the Z dimension.
//   ctb_forced     - Whether to allow text to exceed design constraints.
module TA_constrained_text_block(
        ctb_input_string_array,
        ctb_min_width,
        ctb_max_width,
        ctb_min_height,
        ctb_max_height,
        ctb_thickness,
        ctb_forced = false
        ) {

    block_default_height = TA_estimate_text_block_height(len(ctb_input_string_array), letter_height = ta_std_estimated_letter_height);

    // Find the width of the longest string to determine our default width
    block_default_width = max (concat(
        [
            for(i  = [0 : len(ctb_input_string_array) - 1])
                TA_estimate_string_width(ctb_input_string_array[i], ta_std_estimated_letter_width)
        ]
    ));

    // Determine what the width would be for non-distorted text for the height maximum
    ctb_max_height_ratio = ctb_max_height/block_default_height;
    ctb_max_len_from_height = block_default_width * ctb_max_height_ratio;

    // The maximum ideal width is the smaller of the two constrained values
    ctb_max_ideal_width = min(ctb_max_width, ctb_max_len_from_height);

    // The actual width will only be greater than the ideal width if the min width is greater
    ctb_actual_width = max(ctb_min_width, ctb_max_ideal_width);

    // The height will ideally be the correct proportion to the actual width but will be constrained
    // by the minimum height
    ctb_actual_width_ratio = ctb_actual_width/block_default_width;
    ctb_actual_height = min(max(ctb_min_height, ctb_actual_width_ratio * block_default_height), ctb_max_height);

    log_text_size = str("Text block: ", ctb_input_string_array, " with constraints (width[min/max]/height[min/max]) ([",
                        ctb_min_width, "/", ctb_max_width, "]/[", ctb_min_height, "/", ctb_max_height,
                        "]) resolves to width/height: ", ctb_actual_width, "/", ctb_actual_height);
    PR_log(PR_LOG_INFO, log_text_size);

    TA_sized_text_block(
        stb_input_string_array = ctb_input_string_array,
        stb_approx_width = ctb_actual_width,
        stb_approx_height = ctb_actual_height,
        stb_thickness = ctb_thickness,
        stb_forced = ctb_forced
        );
}