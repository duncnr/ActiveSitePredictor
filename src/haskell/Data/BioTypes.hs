module Data.BioTypes
   (AtomSite(..), AminoAcid(..), AminoAcidSite(..))
   where

import Data.Space3D

data AtomSite = 
   AtomSite {
      a_type :: !String,
      aa_id :: !Int,
      aa_type :: !AminoAcid,
      coord :: !Point }
   deriving 
      (Show)

data AminoAcid = 
   A | R | N | D | C | E | Q | G | H | I | L | K | M | F | P | S | T | W | Y | V
   deriving
      (Show, Eq)

data AminoAcidSite = 
   AminoAcidSite {
      seq_id :: !Int,
      aa :: !AminoAcid,
      coords :: !Point, 
      side_chain_pos :: !(Point, Point) } 
         -- (Ca position, side chain atom centroid)
         --    centroid inclusive of Ca position
   deriving 
      (Show)

