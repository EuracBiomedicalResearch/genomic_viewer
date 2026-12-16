### Function to add popover information to data tracks

## Notes:
# 1) In the popover_data$track.names variable the order of names reflects the order
#    of the tracks in the plot: BW, BED, CAT, BEDPE, GWAS.

## Suppress warnings!
QUIET2 <- suppressWarnings

add_popovers <- function(svg, popover_data, Start, End, cat.collapse, full = TRUE) {
  
  ###--- Initial controls
  # Ensure SVG is a character string
  svg <- as.character(svg)
  if (is.null(svg) || length(svg) != 1 || is.na(svg)) {
    stop("Invalid SVG input.")
  }
  # Check popover metadata
  if (is.null(popover_data) || length(popover_data) == 0) {
    return(svg)
  }
  
  ###--- Extracting SVG elements info and data
  # Parse SVG
  doc <- xml2::read_xml(charToRaw(svg))
  
  # Extract all SVG rectangles
  rects <- xml2::xml_find_all(
    doc,
    "//*[local-name()='rect']"
  )
  
  ###--- Find TRACKS rectangles
  # Extract rectangle information
  rect_info <- data.frame(
    index = seq_along(rects),
    x = QUIET2(as.numeric(xml2::xml_attr(rects, "x"))),
    y = QUIET2(as.numeric(xml2::xml_attr(rects, "y"))),
    width = QUIET2(as.numeric(xml2::xml_attr(rects, "width"))),
    height = QUIET2(as.numeric(xml2::xml_attr(rects, "height"))),
    style = QUIET2(xml2::xml_attr(rects, "style")),
    stringsAsFactors = FALSE
  )
  
  # Identify target rectangles
  track_rect_indices <- which(
    !is.na(rect_info$style) &
      grepl("stroke\\s*:\\s*none", rect_info$style) &
      !grepl("fill\\s*:", rect_info$style)
  )
 
  # Select just rect indices of rects aligned to tracks window
  track_rect_indices <- rect_info$index[
    track_rect_indices[which(
      rect_info$x[track_rect_indices] == rect_info$x[track_rect_indices[1]])]]
  
  
  #### ADD HIC TRACK INTERACTIVE AREA
  
  hic.there <- c("hic" %in% gsub("[0-9]", "", names(popover_data$track.names)))
  if (hic.there){
   hic.area <- list(
    x = rect_info$x[track_rect_indices[2]],
    y = rect_info$y[track_rect_indices[2]],
    width = rect_info$width[track_rect_indices[2]],
    height = rect_info$y[track_rect_indices[2]] +
      rect_info$y[track_rect_indices[3]]
  )
  
   # Check boundaries
    #print(hic.area)
  
  #Add independent interactive rectangle
   len.hic <- length(which(gsub("[0-9]", "", names(popover_data$track.names)) == "hic"))
   hic_rect <- list()
   for (h in 1:len.hic){
     hic_rect[[h]] <- xml2::xml_add_child(
       xml2::xml_root(doc),
       "rect",
       x = as.character(hic.area$x),
       y = as.character(hic.area$y+((hic.area$height/len.hic)*(h-1))),
       width = as.character(hic.area$width),
       height = as.character(hic.area$height/len.hic)
       ## Add color for DEBUG
       # ,fill = "lightblue",
       # `fill-opacity` = "0.2",
       # stroke = "red",
       # `stroke-width` = "2",
       # `pointer-events` = "all"
     )
     # 
     # # Add native SVG tooltip
     # xml2::xml_add_child(
     #   hic_rect,
     #   "title",
     #   "Hi-C track information"
     # )
     ## END DEBUG
   }
   }

  #### END HIC TRACK

  # Exclude first rect (page rect), positioning line and gene tracks (last rect)
  track_rect_indices <- track_rect_indices[c(-1, -2, -length(track_rect_indices))]

  # Keep selected rectangles
  track_rects <- rects[track_rect_indices]
  track_rect_info <- rect_info[track_rect_indices, ]
  
  # ##### To be commented after DEBUG HAS ended
  # #Debugging output
  # cat(
  #   "Number of selected track rectangles:",
  #   length(track_rects), "\n"
  # )
  # print(track_rect_info)
  # print(rect_info[track_rect_indices,])
  # cat("Tutti:")
  # print(rect_info)
  # ##### END To be commented after DEBUG HAS ended
  
  ###--- LARGE REGION MODE: TRACK NAMES ONLY
  
  if (!full) {
    all_track_rects <- as.list(track_rects)
    if (hic.there) {
      all_track_rects <- c(hic_rect, all_track_rects)
    }
    tooltip_function(
      pop.element = all_track_rects,
      pop.data = popover_data,
      track.type = "names"
    )
    return(as.character(doc))
  }
  
  ###--- END LARGE REGION MODE
  
  ### Exclude hic from names temporarily
  
  track.names.tmp <- names(popover_data$track.names)[which(!gsub("[0-9]", "", names(popover_data$track.names)) == "hic")] 
  track.names.tmp <- gsub("[0-9]", "", track.names.tmp)

  ###--- Find BED peaks rectangles
  # Find track rectangles indices of BED tracks
  bed_indices <- which(track.names.tmp == "bed")
  bed_rect_indices <- track_rect_info$index[bed_indices]
  bed_rect_info <- rect_info[bed_rect_indices, ]
  
  # Store BED peak rectangles and their information
  bed_peaks_rect_list <- list()
  bed_peaks_info_list <- list()
  
  for (i in seq_along(bed_indices)) {
    bed_peaks_info <- rect_info %>%
      dplyr::filter(
        y == bed_rect_info$y[i],
        height == bed_rect_info$height[i],
        index != bed_rect_info$index[i],
        !is.na(style)
      )
    
    # Sort rectangles by x
    sorted_bed <- sort_elements_by_x(
      element.info = bed_peaks_info,
      element = rects
    )
    
    bed_peaks_rect_list[[i]] <- sorted_bed$elements
    bed_peaks_info_list[[i]] <- sorted_bed$info
  }
  
  ###--- Find CAT BED peaks rectangles
  # Find track rectangles indices of CAT tracks
  cat_indices <- which(track.names.tmp == "cat")
  cat_rect_indices <- track_rect_info$index[cat_indices]
  cat_rect_info <- rect_info[cat_rect_indices, ]
  
  # Store cat peak rectangles and their information
  cat_peaks_rect_list <- list()
  cat_peaks_info_list <- list()
  
  for (i in seq_along(cat_indices)) {
    cat_peaks_info <- rect_info %>%
      dplyr::filter(
      # Entire peak rectangle must be inside the CAT track
      y >= cat_rect_info$y[i],
      y + height <= cat_rect_info$y[i] + cat_rect_info$height[i],
      x >= cat_rect_info$x[i],
      x + width <= cat_rect_info$x[i] + cat_rect_info$width[i],
      index != cat_rect_info$index[i],
      !is.na(style),
      grepl("fill\\s*:", style)
      )

    # Sort CAT peaks by x
    sorted_cat <- sort_elements_by_x(
      element.info = cat_peaks_info,
      element = rects
    )

    cat_peaks_rect_list[[i]] <- sorted_cat$elements
    cat_peaks_info_list[[i]] <- sorted_cat$info
  }
  
  ###--- Find BEDPE loops polygons
  # Extract all SVG polygons
  polygons <- xml2::xml_find_all(
    doc,
    "//*[local-name()='polygon']"
  )
  
  ###--- Find TRACKS polygons
  # Extract polygons information
  polygon_info <- data.frame(
    index = seq_along(polygons),
    points = xml2::xml_attr(polygons, "points"),
    style = xml2::xml_attr(polygons, "style"),
    stringsAsFactors = FALSE
  )
  
  # Add column with y coordinate
  polygon_info <- polygon_info %>%
    dplyr::mutate(
      x = vapply(points, function(p) {
        coords <- QUIET2(as.numeric(
          unlist(strsplit(trimws(p), "[,[:space:]]+"))
        ))
        coords[1]
      }, numeric(1)),
      
      y = vapply(points, function(p) {
        coords <- QUIET2(as.numeric(
          unlist(strsplit(trimws(p), "[,[:space:]]+"))
        ))
        coords[2]
      }, numeric(1))
    )
  
  # Find track rectangles indices of BEDPE tracks
  bedpe_indices <- which(track.names.tmp == "bedpe")
  bedpe_rect_indices <- track_rect_info$index[bedpe_indices]
  bedpe_rect_info <- rect_info[bedpe_rect_indices, ]
  
  # Store BEDPE peak polygons and their information
  bedpe_peaks_polygon_list <- list()
  bedpe_peaks_info_list <- list()
  
  for (i in seq_along(bedpe_indices)) {
    bedpe_peaks_info <- polygon_info %>%
      dplyr::filter(
        y == bedpe_rect_info$y[i],
        !is.na(style)
      )
    
    # Sort bedpe peaks by x
    sorted_bedpe <- sort_elements_by_x(
      element.info = bedpe_peaks_info,
      element = polygons
    )
    
    bedpe_peaks_polygon_list[[i]] <- sorted_bedpe$elements
    bedpe_peaks_info_list[[i]] <- sorted_bedpe$info
  }
  
  ###--- Find GWAS circles
  # Extract all SVG circles
  circles <- xml2::xml_find_all(
    doc,
    "//*[local-name()='circle']"
  )
  
  ###--- Find TRACKS circles
  # Extract circles information
  circle_info <- data.frame(
    index = seq_along(circles),
    x = QUIET2(as.numeric(xml2::xml_attr(circles, "cx"))),
    y = QUIET2(as.numeric(xml2::xml_attr(circles, "cy"))),
    r = QUIET2(as.numeric(xml2::xml_attr(circles, "r"))),
    style = QUIET2(xml2::xml_attr(circles, "style"))
  )
  
  # Find track rectangles indices of GWAS tracks
  gwas_indices <- which(track.names.tmp == "gwas")
  gwas_rect_indices <- track_rect_info$index[gwas_indices]
  gwas_rect_info <- rect_info[gwas_rect_indices, ]
  
  # Store gwas circles and their information
  gwas_circle_list <- list()
  gwas_circle_info_list <- list()
  
  for (i in seq_along(gwas_indices)) {
    gwas_info <- circle_info %>%
      dplyr::filter(
        y >= gwas_rect_info$y[i],
        y <= gwas_rect_info$y[i] + gwas_rect_info$height[i],
        !is.na(style)
      )
    
    # Sort gwas peaks by x
    sorted_gwas <- sort_elements_by_x(
      element.info = gwas_info,
      element = circles
    )
    
    gwas_circle_list[[i]] <- sorted_gwas$elements
    gwas_circle_info_list[[i]] <- sorted_gwas$info
  }
  

    # debug
  # cat("All circles info")
  # print(circle_info)
  # cat("gwas tracks rectangles\n ")
  # print(gwas_rect_info)
  # cat("Bed peaks circles\n ")
  # print(gwas_circle_info_list)
  #   # end debug
  
  ###--- Add tooltip
  ## Track rectangles
  all_track_rects <- as.list(track_rects)
  # Add hic_rect as the first element only if Hi-C data are present
  if (hic.there) {
    all_track_rects <- c(hic_rect, all_track_rects)
  }
  tooltip_function(pop.element = all_track_rects,
                   pop.data = popover_data,
                   track.type = "names"
                   )
  ## Bed peaks
  for (i in seq_along(bed_peaks_rect_list)) {
    tooltip_function(
      pop.element = bed_peaks_rect_list[[i]],
      pop.data = popover_data$bed.tabs[[i]],#bed_peaks_info_list[[i]],
      track.type = "bed"
    )
  }
  ## Cat Bed peaks
  for (i in seq_along(cat_peaks_rect_list)) {
    cat_tooltip_YN <- check_track_tooltips(
      data = popover_data$cat.tabs[[i]],
      chromstart = Start,
      chromend = End
    )
  
  if (cat_tooltip_YN == TRUE | cat.collapse[i] == TRUE) {
    # Add CAT tooltips
    tooltip_function(
      pop.element = cat_peaks_rect_list[[i]],
      pop.data = popover_data$cat.tabs[[i]],
      track.type = "cat"
    )
  } else {
    xml2::xml_add_child(
      cat_peaks_rect_list[[i]],
      "title",
      "Too many elements.\nSee Data tab for details"
    )
    }
  }
  # for (i in seq_along(cat_peaks_rect_list)) {
  #   tooltip_function(
  #     pop.element = cat_peaks_rect_list[[i]],
  #     pop.data = popover_data$cat.tabs[[i]],#bed_peaks_info_list[[i]],
  #     track.type = "cat"
  #   )
  # }
  
  ## Bedpe loops 
  for (i in seq_along(bedpe_peaks_polygon_list)) {
    tooltip_function(
      pop.element = bedpe_peaks_polygon_list[[i]],
      pop.data = popover_data$bedpe.tabs[[i]],#bed_peaks_info_list[[i]],
      track.type = "bedpe"
    )
  }
  
  ## GWAS SNPs
  for (i in seq_along(gwas_circle_list)) {
    tooltip_function(
      pop.element = gwas_circle_list[[i]],
      pop.data = popover_data$gwas.tabs[[i]],#bed_peaks_info_list[[i]],
      track.type = "gwas"
    )
  }

  
  # Return modified SVG
  svg_out <- as.character(doc)
  
  return(svg_out)
}


## Helper function to sort SVG elements
sort_elements_by_x <- function(element.info, element) {
  # Determine sorting order
  ord <- order(element.info$x)
  # Reorder rectangle information
  sorted_info <- element.info[ord, , drop = FALSE]
  # Reorder corresponding SVG elements
  sorted_element <- element[sorted_info$index]
  
  list(info = sorted_info,
    elements = sorted_element)
}


### Helper function to identify polygons boundaries
get_polygon_bounds <- function(polygon) {
  
  points <- xml2::xml_attr(polygon, "points")
  
  coords <- QUIET2(as.numeric(
    unlist(
      strsplit(
        trimws(points),
        "[,[:space:]]+"
      )
    )
  ))
  
  if (length(coords) < 6 || length(coords) %% 2 != 0) {
    return(c(
      x = NA, x_max = NA,
      y_min = NA, y_max = NA
    ))
  }
  
  coords <- matrix(coords, ncol = 2, byrow = TRUE)
  
  c(
    x = min(coords[, 1]),
    x_max = max(coords[, 1]),
    y_min = min(coords[, 2]),
    y_max = max(coords[, 2])
  )
}


## Function to specify popover content
tooltip_function <- function(pop.element, pop.data, track.type){
  for (i in seq_along(pop.element)) {
    
    # Preserve existing fill behaviour, but make the
    # rectangle transparent and hoverable
    xml2::xml_set_attr(
      pop.element[[i]],
      "fill",
      "transparent"
    )
    
    xml2::xml_set_attr(
      pop.element[[i]],
      "pointer-events",
      "all"
    )
    
    ## START DEBUG
    ### Change to TRUE for displaying elements outline
    if (FALSE){
      # Apply red outline without changing other style properties !JUST FOR DEBUG!
      style <- xml2::xml_attr(
        pop.element[[i]],
        "style"
      )
  
      style <- paste(
        style,
        "stroke: red !important;",
        "stroke-width: 3px !important;",
        "pointer-events: all;"
      )
  
      xml2::xml_set_attr(
        pop.element[[i]],
        "style",
        style
      )
    }
    ## STOP DEBUG SECTION
    
    # Add tooltip
    tooltip <- xml2::xml_add_child(
      pop.element[[i]],
      "title"
    )
    
    ## Define popover text based on track type
    if (track.type == "names"){
      pop.text <- paste0(
        "TRACK #", i,
        "\nTrack: ", pop.data$track.names[i])
    } else if (track.type == "bed"){
      if (is.na(pop.data$start[i]) | is.na(pop.data$end[i]) |
          pop.data$start[i] == "" | pop.data$end[i] == "") {
        next
      }
      pop.text <- paste0(
        "BED PEAK #", i,
        "\nPosition: ", pop.data$chr[i], ":", pop.data$start[i], "-", pop.data$end[i],
        "\nPeak length: ", pop.data$end[i]-pop.data$start[i], "bp")
    } else if (track.type == "cat"){
      pop.text <- paste0(
        "CAT PEAK #", i,
        "\nPosition: ", pop.data$chr[i], ":", pop.data$start[i], "-", pop.data$end[i],
        "\nPeak length: ", pop.data$end[i]-pop.data$start[i], "bp",
        "\nCategory: ", pop.data$category[i])
    } else if (track.type == "bedpe"){
      pop.text <- paste0(
        "BEDPE LOOP #", i,
        "\nAnchor A: ", pop.data$chrA[i], ":", pop.data$startA[i], "-", pop.data$endA[i],
        "\nAnchor B: ", pop.data$chrB[i], ":", pop.data$startB[i], "-", pop.data$endB[i],
        "\nLoop length: ", pop.data$endB[i]-pop.data$startA[i], "bp")
    } else if (track.type == "gwas"){
      pop.text <- paste0(
        "GWAS variant #", i,
        "\nPosition: ", pop.data$chrom[i], ":", pop.data$pos[i],
        "\nID: ", pop.data$snp[i],
        "\np-value: ", pop.data$p[i])
    } 
    
    
    xml2::xml_text(tooltip) <- pop.text
  }
}


##### Helper function for expanded CAT files

# This function is used to prevent tooltip display when more that 6 rows are required to see all data.
check_track_tooltips <- function(data, chromstart, chromend) {
  
  # Same ordering as plotRanges
  data <- data[order(data$end - data$start, decreasing = TRUE), ]
  # Define wiggle
  wiggle <- abs(abs(chromend - chromstart) * 0.005)
  # transform into a matrix
  data_matrix <- as.matrix(
    data[, c("start", "end")]
  )
  # Add row colum as expected by plotgardener checkRows
  data_matrix <- cbind(
    data_matrix,
    row = 0
  )
  
  # Assign rows without restriction
  row_data <- plotgardener:::checkRow(
    data_matrix,
    maxRows = nrow(data),
    rowCol = 2,
    wig = wiggle
  )
  
  # Number of required rows
  n_rows <- max(row_data[, "row"], na.rm = TRUE)
  
  tooltip_YN <- n_rows <= 5
  return(tooltip_YN)
}
