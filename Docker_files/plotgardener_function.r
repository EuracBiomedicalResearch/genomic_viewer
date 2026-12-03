## Genomic tracks plotting

plotgardener.shiny.function <- function(bw.file,
                                        hic.file,
                                        bed.file,
                                        bedpe.file,
                                        bw.names,
                                        hic.names,
                                        bed.names,
                                        bedpe.names,
                                        gwas.file,
                                        gwas.names,
                                        cat.file,
                                        cat.names,
                                        cat.collapse,
                                        chr,
                                        start,
                                        end,
                                        bw.mode,
                                        bw.autoscale,
                                        expand.transcripts,
                                        genes.hgnc,
                                        genome,
                                        cytoband,
                                        ideogram)
{

  ## Shorter and a bit more explicit. Could also call it SHUTUP, but it's too
  ## long :)
  QUIET <- suppressMessages

  ################################## INIZIO PREPROCESSING OF FILES ####################

  #### prepare data for plotting when needed:

  ## Get sizes of chromosomes to scale their sizes, used for genomic annotation tracks
  # define organism
  if (genome %in% c("hg19", "hg38", "T2T")){
    org <- "Hsapiens"
  } else if (genome %in% c("mm10", "mm39")){
    org <- "Mmusculus"
  }
  # define TxDb
  tx_db <- get(paste("TxDb.", org, ".UCSC.", genome, ".knownGene", sep=""))
  chromSizes <- GenomeInfoDb::seqlengths(tx_db)
  maxChromSize <- max(chromSizes)

  # define assembly for non-default genomes
  if (genome == "mm39"){
    genome <- assembly(Genome = "mm39",
                     TxDb = "TxDb.Mmusculus.UCSC.mm39.knownGene",
                     OrgDb = "org.Mm.eg.db",
                     BSgenome = "BSgenome.Mmusculus.UCSC.mm39")

  } else if (genome == "T2T") {
    genome <- assembly(Genome = "T2T",
                    OrgDb = "org.Hs.eg.db",
                    TxDb = "TxDb.Hsapiens.UCSC.T2T.knownGene",
                    BSgenome = "BSgenome.Hsapiens.NCBI.T2T.CHM13v2.0",
                    gene.id.column = "SYMBOL")
  }

  # Calculate the max y-axis scale value for bigwig depending on the user selected option. A value will be assigned to each bw.
  # Default option will be to use a unique scale for each file

  maxScore <- 10
  if(length(bw.file) > 0){
    maxScore <- list()
    nameScore <- c()
    # set max y when autoscale is not selected (autoscale all samples together)
    if(is.null(bw.autoscale)){
      for (i in 1:length(bw.file)){
        maxScore[[i]] <- round(max(readBigwig(bw.file[i], chrom = paste("chr", chr, sep=""), chromstart = start, chromend = end)$score), 1)
      }
      if (!max(unlist(maxScore)) == 0){
        maxScore <- rep(list(c(0, round(max(unlist(maxScore)), 1))), length(bw.file))
      } else {
        maxScore <- rep(list(c(0, 10)), length(bw.file))
      }
    } else if (length(bw.autoscale) == length(bw.file)) {
      # Individual autoscale checked
      maxScore <- rep(list(NULL), length(bw.file))
    } else { #maxScore <- list()
      # Grouped autoscale selected
      for (l in 1:length(bw.autoscale)){
        maxGroup <- sapply(bw.autoscale[[l]], function(x) max(readBigwig(bw.file[which(bw.names == x)], chrom = paste("chr", chr, sep=""), chromstart = start, chromend = end)$score))
        maxScore <- c(maxScore, rep(list(c(0, round(max(maxGroup), 1))), length(bw.autoscale[[l]])))
        nameScore <- c(nameScore, bw.names[which(bw.names %in% bw.autoscale[[l]])])
      }
      maxScore <- c(maxScore, rep(list(NULL), length(bw.file) - length(maxScore)))
      nameScore <- c(nameScore, setdiff(bw.names, nameScore))
      names(maxScore) <- nameScore
      # Sort scores according to samples names in bw.names as defined in config so you loop on them correctly in the plot section
      maxScore <- maxScore[order(match(names(maxScore), bw.names))]
    }

  # Add colors based on bigwig score to be used in the Heatmap version of bigwig tracks
    ## Conditional binsize
    if ((end - start) < 10e+05){
      binsize = NA
    } else if ((end - start) >= 10e+05 & (end - start) < 5e+06){
      binsize = 5000
    } else if ((end - start) >= 5e+06 & (end - start) < 50e+06){
      binsize = 50000
    } else if ((end - start) >= 50e+06 & (end - start) < 200e+06){
      binsize = 500000
    } else {
      binsize = 1000000
    }

    ## Define binning of the selected region
    if (bw.mode == "Heatmap" | bw.mode == "Profile and Heatmap"){
      if(!is.na(binsize)){
       bin <- seq(from = start, to = end, by = binsize)
    ## Subset the bw file based on the new binning and assign score for colouring
       score.new <- c()
        start.new <- c()
        end.new <- c()
        bw.list <- list()
       hm.colors <- list()
        for (i in 1:length(bw.file)){
          bw <- readBigwig(bw.file[i], chrom = paste("chr", chr, sep=""), chromstart = start, chromend = end)
          for (b in 1:length(bin)){
             score.new <- c(score.new, mean(bw$score[which(bw$start >= bin[b] & bw$end <= (bin[b]+binsize))]))
             start.new <- c(start.new, bin[b])
            end.new <- c(end.new, bin[b]+binsize)
           }

        bw.new <- data.frame(chr=paste("chr",chr, sep=""),
                         start=start.new,
                         end=end.new,
                         score=score.new)
         bw.list[[i]] <- bw.new
          hm.colors[[i]] <- mapColors(vector = score.new, palette = colorRampPalette(c("#2D3164", "#E4DA64", "#E6d25c", "#EAB720","#EAA928", "#E89E16", "#F1731D", "#F5191C")), range = c(0, 50)) #c("white","#4Cb9cc", "#005691","#00366C")
        }
       } else {
         hm.colors <- list()
           for (i in 1:length(bw.file)){
             bwScore <- c(readBigwig(bw.file[i], chrom = paste("chr", chr, sep=""), chromstart = start, chromend = end)$score)
              hm.colors[[i]] <- mapColors(vector = bwScore, palette = colorRampPalette(c("#2D3164", "#E4DA64", "#E6d25c", "#EAB720","#EAA928", "#E89E16", "#F1731D", "#F5191C")), range = c(0, 50)) #c("white","#4Cb9cc", "#005691","#00366C")
         }
       }
    }
  }

  # To avoid loading too heavy data just read a specific chrom region
  # Do this only if the region to be plotted is larger than the hiC map resolution
  hicDataChromRegion <- list()
  if (length(hic.file) > 0) {
    if ((end - start >= 15000)) {
      for (i in 1:length(hic.file)) {
        # Conditional resolution based on plotting region size
        if ((end - start) <= 25000) {
          resolution = 15000
        } else if ((end - start) > 25000 & (end - start) <= 10e+05) {
          resolution = 25000
        } else if ((end - start) > 10e+05 & (end - start) <= 5e+06) {
          resolution = 100000
        } else {
          resolution = 500000
        }

        # Ensure resolution availability
        if (resolution %in% strawr::readHicBpResolutions(hic.file[i])) {
          hic.res <- resolution
        } else {
          available.res <- strawr::readHicBpResolutions(hic.file[i])
          hic.res <- available.res[which.min(abs(available.res - resolution))]
        }

        # Ensure chromosome naming compatibility
        if (length(grep("chr", strawr::readHicChroms(hic.file[i])$name)) > 0) {
          hic.chrom <- paste0("chr", chr)
        } else {
          hic.chrom <- as.character(chr)
        }
        # Ensure normalization method availability
        if ("KR" %in% strawr::readHicNormTypes(hic.file[i])) {
          hic.norm <- "KR"
        } else {
          hic.norm <- strawr::readHicNormTypes(hic.file[i])[1]
        }

        hicDataChromRegion[[i]] <- QUIET(
          readHic(
            file = hic.file[i],
            chrom = hic.chrom,
            assembly = genome,
            chromstart = start,
            chromend = end,
            resolution = hic.res,
            res_scale = "BP",
            norm = hic.norm
          )
        )
      }
    }
  }

  ################################## END PREPROCESSING OF FILES ####################

  #--------------------------------------------------------- generate the plot
  #####------------------------------------------------ PAGE

  ## Set parameters regarding the region that we would like to visualize. Those can be imported from every plot that we want to add.
  params <- pgParams(
    chrom = paste("chr", chr, sep=""), chromstart = start, chromend = end,
    assembly = genome,
    x = 0, just = c("left", "bottom"),
    width = 16, length = 16, default.units = "cm")

  # Define counter for y coordinate:
  y.coord <- 0

  ## Create a plotgardener page
  page.height <- 20.1
  conv <- (page.height-6)/((2*length(bw.file))+(0.75*length(bed.file))+(0.75*length(bedpe.file))+(length(hic.file)*3)+(0.75*length(cat.file))+(length(gwas.file)*2))
  if ( conv > 1)
    conv <-  1 # to avoid plotting data too big

  QUIET(
    pageCreate(
      width = 16, height = page.height, default.units = "cm", showGuides = F,
      xgrid = 0, ygrid = 0) )

  ##### - Plot a segment to have the starting point for whatever other graph
  ## Plot fictitious range
  QUIET( plotRanges(data = data.frame(chr = paste("chr", chr, sep=""),
                                     start = start, end = end),
                    params = params, fill = "#7ecdbb", linecolor = NA,
                    y = y.coord, height = 0.1) )
  y.coord <- y.coord + 0.1

  #####------------------------------------------------ HiC Matrix
  ## Plot Hi-C data in region
  if(isEmpty(hicDataChromRegion)){} else {
    for (i in 1:length(hicDataChromRegion)){
      if(nrow(hicDataChromRegion[[i]][1]) <= 1){} else {
        hicPlot <- QUIET( plotHicTriangle(data = hicDataChromRegion[[i]],
                                          zrange = c(0, 100), params = params,
                                          y = paste0(3.2*conv, "b"),  height = 3*conv) )

        ## Add text labels
        QUIET( plotText(
          label = hic.names[i], fontsize = 10*(conv+0.2)*conv,
          fontcolor = "black", x = -0.5, y = paste(-1*conv,"b", sep=""),
          just = c("right", "bottom"), params = params) )

        ## Add heatmap legend
        QUIET( annoHeatmapLegend(
          plot = hicPlot, x = 6.5, y = paste(-1.8*conv,"b", sep=""),
          width = 0.10, height = 0.7, fontsize = 10*(conv+0.2),
          just = c("right", "top"), fontcolor = "black"
        ) )
        ## Increment y coord
        y.coord <- y.coord+(3.2*conv)
      }
    }
  }

  #####------------------------------------------------ BIGWIGS
  ## Conditional binsize applied as defined in rows 15 to 24

  ## Plot signal and text track data bw files

  if(length(bw.file) > 0) {
    if (bw.mode == "Profile" | bw.mode == "Profile and Heatmap") {
      for (i in 1:length(bw.file)) {
        # Bw signal
        QUIET( plotSignal(
          data = bw.file[i],
          binSize = binsize,
          binCap = F,
          scale = T,
          fontsize = 8*(conv+0.2),
          col = rep(paletteer_d("ggthemes::Hue_Circle"), 2)[i],
          linecolor = rep(paletteer_d("ggthemes::Hue_Circle"), 2)[i],
          fill = rep(paletteer_d("ggthemes::Hue_Circle"), 2)[i],
          range = maxScore[[i]],
          params = params,
          y = paste(1.5*conv, "b", sep=""),
          height = 1.4*conv) )

        ## Add text labels
        QUIET( plotText(
          label = bw.names[i], fontsize = 10*(conv+0.2),
          fontcolor = rep(paletteer_d("ggthemes::Hue_Circle"), 2)[i],
          x = -0.5, y = paste(-0.5*conv, "b", sep=""),
          just = c("right", "bottom"), params = params) )
        ## Increment y coord
        y.coord <- y.coord+(1.5*conv)
      }
    }

    ## Plot bigwig as heatmap
    if (bw.mode == "Heatmap" | bw.mode == "Profile and Heatmap"){
      for (i in 1:length(bw.file)){
        # bed signal
        if(!is.na(binsize)){
          hm.plot <- QUIET(
            plotRanges(data = bw.list[[i]], collapse = TRUE, fill = hm.colors[[i]],
                       y = paste(0.75*conv, "b", sep=""), height = conv*0.75,
                       params = params) )
        } else {
          hm.plot <- QUIET(
            plotRanges(data = bw.file[i], collapse = TRUE, fill = hm.colors[[i]],
                       y = paste(0.75*conv, "b", sep=""), height = conv*0.75,
                       params = params) )
        }

        ## Add text labels
        QUIET(
          plotText(label = bw.names[i], fontsize = 10*(conv+0.2),
                   fontcolor = rep(paletteer_d("ggthemes::Hue_Circle"), 2)[i],
                   x = -0.5, y = "0b", just = c("right", "bottom"),
                   params = params) )

        ## Increment y coord
        y.coord <- y.coord+(0.75*conv)
      }

      ## Add heatmap legend just once
      annoHeatmapLegend(
        plot = hm.plot, fontcolor = "black",
        x = 6.5, y = "-0.5b", just = c("left", "top"),
        width = 0.10, height = 0.5, fontsize = 10*(conv+0.2) )
    }
  }

  #####------------------------------------------------ BED
  ## Plot bed files
  if(length(bed.file) > 0){
    # plot as ranges or as density based on the width of the genomic region
     for (i in 1:length(bed.file)){
       ## BED files
       if(endsWith(bed.file[i], ".bed") == TRUE){
         bed.track.h = 0.75
          if(end - start <= 10e+6){
         # bed signal
        QUIET(
        plotRanges(data = bed.file[i],
                      collapse = endsWith(bed.file[i], ".bed"),
                      fill = as.character(rep(paletteer_d("ggthemes::excel_Ion_Boardroom"), 5)[i]),
                      y = paste(bed.track.h*conv, "b", sep=""), height = bed.track.h*conv,
                      params = params) )
       } else {
         bed.den <- read.csv.sql(bed.file[i],
                                 paste0("select V1, V2 from file where V1 = '",
                                       paste0("chr", chr), "'"), sep="\t",
                                 header = FALSE, eol = "\n")
         bed.density.plot <- ggplot(bed.den, aes(x = V2)) +
           geom_density(fill = as.character(rep(paletteer_d("ggthemes::excel_Ion_Boardroom"), 5)[i]), alpha = 0.7, bw = 50000, color = as.character(rep(paletteer_d("ggthemes::excel_Ion_Boardroom"), 5)[i])) +
           xlim(start, end) +
           theme_void() +
           theme(
             plot.margin = grid::unit(c(0,-7.4,0,-7.4), "mm"),
             axis.text = element_blank(),
             axis.title = element_blank(),
             axis.ticks = element_blank(),
             axis.line = element_blank(),
             legend.position = "none",
             panel.spacing = unit(0, "mm")
           )
           #theme(plot.margin = grid::unit(c(0,0,0,0), "mm"))
         bed.den <- NULL
         QUIET(
           plotGG(bed.density.plot, x = 0, paste(bed.track.h*conv, "b", sep=""),
                  height = bed.track.h*conv, width = 16, params = params) )
         
         ## DEBUG
         gt <- ggplotGrob(bed.density.plot)

         ## END DEBUG
          } 
       }
         # BAM files
         else {
           if(end - start <= 10e+6){
             bed.track.h = 6
             # bam signal
             QUIET(
               plotRanges(data = bed.file[i],
                          collapse = endsWith(bed.file[i], ".bed"),
                          fill = as.character(rep(paletteer_d("ggthemes::excel_Ion_Boardroom"), 5)[i]),
                          y = paste(bed.track.h*conv, "b", sep=""), height = bed.track.h*conv,
                          params = params) )
            } else {
              bed.track.h = 0.75
           bam.den <- plotgardener:::read_rangeData(
             data = bed.file[i],
             assembly = plotgardener:::parseAssembly(genome),
             chrom = paste0("chr", chr),
             start = start,
             end = end
           )
           bam.density.plot <- ggplot(bam.den, aes(x = start)) +
             geom_density(fill = as.character(rep(paletteer_d("ggthemes::excel_Ion_Boardroom"), 5)[i]), alpha = 0.7, bw = 50000, color = as.character(rep(paletteer_d("ggthemes::excel_Ion_Boardroom"), 5)[i])) +
             xlim(start, end) +
             theme_void() +
             theme(
               plot.margin = grid::unit(c(0,-7.4,0,-7.4), "mm"),
               axis.text = element_blank(),
               axis.title = element_blank(),
               axis.ticks = element_blank(),
               axis.line = element_blank(),
               legend.position = "none",
               panel.spacing = unit(0, "mm")
             )
           bam.den <- NULL
           QUIET(
             plotGG(bam.density.plot, x = 0, paste(bed.track.h*conv, "b", sep=""),
                    height = bed.track.h*conv, width = 16, params = params) )
         }
       }
       ## Add text labels
       QUIET(
         plotText(label = bed.names[i], fontsize = 10*(conv+0.2),
                  fontcolor = rep(paletteer_d("ggthemes::excel_Ion_Boardroom"), 5)[i],
                  x = -0.5, y = "0b", just = c("right", "bottom"),params = params) )
       ## Increment y coord
       y.coord <- y.coord+(bed.track.h*conv)
     }
  }

  #####------------------------------------------------ CATEGORICAL BED
  ## Plot categorical bed files
  if(length(cat.file) > 0){
    ## Assign x axis position
    x.pos  <-  16.45
    for (i in 1:length(cat.file)){
      if(cat.collapse[i] == TRUE){
        cat.track.h = 0.75
        } else {
        cat.track.h = 1.5}
      # bed positions
      QUIET(
        plotRanges(data = cat.file[i], collapse = cat.collapse[i],
                   fill = colorby("category",
                                  palette =  colorRampPalette(c(paletteer_d("ggthemr::flat"),
                                                                paletteer_d("ggthemes::Nuriel_Stone"))[1:length(unique(read_delim(cat.file[i], "\t", col_names = T, show_col_types = F)$category))])),
                   y = paste(cat.track.h*conv, "b", sep=""), height = cat.track.h*conv,
                   spaceWidth = 0.005,
                   params = params) )

      ## Add text labels
      QUIET(
        plotText(label = cat.names[i],
                 fontsize = 10*(conv+0.2), fontcolor = "black",
                 x = -0.5, y = "0b", just = c("right", "bottom"),
                 params = params) )

      ## Increment y coord
      y.coord <- y.coord+(cat.track.h*conv)

      ## Calculate legend height
      cat.h <- (0.35*length(c(unique(read_delim(cat.file[i], "\t", col_names = T, show_col_types = F)$category)))*(conv+0.2))
      legend <-  c(sort(unique(read_delim(cat.file[i], "\t", col_names = T, show_col_types = F)$category)))
      if(i > 1 && all(legend == sort(unique(read_delim(cat.file[i-1], "\t", col_names = T, show_col_types = F)$category)))){
        next
      } else {
        QUIET(
          plotLegend(
            legend = legend,
            fill = as.character(c(paletteer_d("ggthemr::flat"), paletteer_d("ggthemes::Nuriel_Stone"))[1:length(unique(read_delim(cat.file[i], "\t", col_names = T, show_col_types = F)$category))]),
            border = FALSE, x = x.pos, y = paste(-cat.h, "b", sep = ""),
            width = 1.5, height = cat.h, just = c("left", "top"),
            default.units = "cm", fontsize = 10*(conv+0.2)) )
      }

      ## Increment x axis position
      x.pos <- x.pos+0.8
    }
  }
  #####------------------------------------------------ HiC LOOPS
  ## Plot loop annotations
  if(length(bedpe.file) > 0) {
    bedpe.h <- 2*conv
    for (i in 1:length(bedpe.file)){
      QUIET(
        plotPairsArches(data = bedpe.file[i], y = paste(bedpe.h, "b", sep=""),
                        height = 2*conv, fill = "black", linecolor = "black",
                        flip = TRUE, params = params) )
      QUIET(
        plotText(label = bedpe.names[i], fontsize = 10*(conv+0.2),
                 fontcolor = "black", x = -0.5, y = paste0(-0.5*conv, "b"),
                 just = c("right", "top"), params = params) )
      ## Increment y coord
      y.coord <- y.coord+(2*conv)
    }
  }

  #####------------------------------------------------ GWAS Manhattan
  ## Plot Manhattan for GWAS
  if(length(gwas.file) > 0){
    for (i in 1:length(gwas.file)){
     man.plot <-  QUIET(
       plotManhattan(
         data = gwas.file[i], params = params,
         fill = colorby("p", palette = colorRampPalette(paletteer_c("grDevices::Plasma", 30))),
         trans = "-log10", sigLine = TRUE, col = "grey", lty = 2,
         range = c(0, 10), y = "0b", height = 2*conv, just = c("left", "top")) )
     ## Annotate y-axis
     QUIET( annoYaxis(plot = man.plot, axisLine = F, fontsize = 8*(conv+0.2)) )
     ## Plot y-axis label
     QUIET(
       plotText(
         label = "-log10(p)", x = -1, y = "0b", rot = 90,
         fontsize = 9*(conv+0.2), fontface = "bold", just = c("left, bottom"),
         params = params) )
      ## Add text labels
      QUIET(
        plotText(
          label = gwas.names[i], fontsize = 8*(conv+0.2), fontface = "bold",
          fontcolor = "black", x = -1.25, y = "0b", just = c("right", "center"),
          params = params) )
      ## Increment y coord
      y.coord <- y.coord+(2*conv)
    }
  }


  #####------------------------------------------------ GENE and GENOME TRACKS

  # If the genomic region to be plotted is shorted than 10 Mb plot genes or transcript tracks, otherwise plot just genes density
  if(end - start <= 10e+6){
    ## Plot gene track
    if(!expand.transcripts == TRUE){
      QUIET( plotGenes(y = "1.5b", height = 1.5, params = params) )
      QUIET(
        plotText(
          label = "Gene", fontsize = 10*(conv+0.2), fontcolor = "black",
          x = -0.5, y = "0b", just = c("right", "bottom"), params = params) )
      y.coord = y.coord + 1.5
      } else {
        QUIET(
         plotTranscripts(y = "3b", height = 3, params = params,
                         labels = "both") )
        QUIET(
          plotText(
            label = "Transcripts", fontsize = 10*(conv+0.2),
            fontcolor = "black", x = -0.5, y = "0b",
            just = c("right", "bottom"), params = params) )
        y.coord = y.coord + 3
      }
  } else {
    gene.density.plot <- ggplot(filter(genes.hgnc, chromosome_name == chr),
                                aes(x = start_position)) +
      geom_density(fill = "skyblue", alpha = 0.7, bw = 100000, color = "skyblue") +
      xlim(start, end) +
      theme_void() +
      theme(
        plot.margin = grid::unit(c(0,-7.4,0,-7.4), "mm"),
        axis.text = element_blank(),
        axis.title = element_blank(),
        axis.ticks = element_blank(),
        axis.line = element_blank(),
        legend.position = "none",
        panel.spacing = unit(0, "mm")
      )

    QUIET(
      plotGG(gene.density.plot, x = 0, y = "1.5b", height = 1.5,
             width = 16, params = params) )
    QUIET(
      plotText(
        label = "Gene density", fontsize = 10*(conv+0.2), fontcolor = "black",
        x = -0.5, y = "0b", just = c("right", "bottom"), params = params) )
    y.coord = y.coord + 1.5
  }

  ## Plot genome label
  QUIET(
    plotGenomeLabel(params = params, y = "0.5b", scale = "Mb",
                    fontsize = 11*(conv+0.2)) )
  y.coord = y.coord + 1

  #####------------------------------------------------ CHROMOSOME IDEOGRAM
  if(ideogram == TRUE) {
    # Taken from an instance of plotIdeogram("chr1", assembly = "hg19")
    colors <- c("gneg"    = "#FFFFFF",
                "gpos25"  = "#DEE0E4",
                "gpos50"  = "#D0D3D9",
                "gpos75"  = "#C3C6CE",
                "gpos100" = "#B5B9C3",
                "acen"    = "#d7e9b4",
                "gvar"    = "#A8ADB8",
                "stalk"   = "#c4e3f2")
    ## Define region and cytoband data
    chrom <- paste0("chr", chr)
    region <- pgParams(chrom = chrom, chromstart = start, chromend = end,
                       assembly = genome)
    cytoband_data <- dplyr::filter(cytoband, seqnames == chrom)
    ## Plot cytoband as ggplot object and add zoom highlight
    ideo <- ggplot(cytoband_data, aes(y = seqnames, xmin = start, xmax = end,
                                      fill = gieStain)) +
      geom_rect(aes(ymin = 0, ymax = 2)) +
      ggchicklet:::geom_rrect(aes(xmin=0, xmax=max(end), ymin = 0, ymax = 2),
                              fill="transparent", color="slategray") +
      theme_void() +
      theme(legend.position = "none") +
      scale_fill_manual(values = colors) +
      annotate(geom = "rect", ymin = 0, ymax = 2,
               xmin = region$chromstart, xmax = region$chromend,
               color = "darkred", fill = "darkred", alpha = 0.5) +
      scale_x_continuous(expand = c(0, 0))

    chromLen <- chromSizes[[chrom]]
    ideogramPlot <- QUIET(
      plotGG(ideo, x = 0.5 , y = "1.75b",width = 15 * chromLen / maxChromSize,
             height = 0.5, params = region, just = c("left", "bottom"),
             default.units = "cm") )
    ## Needed for annoZoomLines
    ideogramPlot$chrom <- chrom

    ## Increment y coord
    y.coord <- y.coord + 0.10
    ## Add zoom-in lines
    QUIET(
      annoZoomLines(plot = ideogramPlot, chrom = chrom,
                    chromstart = start/chromLen, chromend = end/chromLen,
                    y0 = y.coord, x1 = c(0, 16), y1 = y.coord - 0.4,
                    default.units = "cm", just = c("left", "bottom")) )
  }
}
