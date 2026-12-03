module Data.Aggregate
   (AminoAcidSite(..), aggregate_pipe)
   where

import Data.Space3D
import Data.Parser (AtomSite(..), AminoAcid(..))

import qualified Data.List as L

data AminoAcidSite = 
   AminoAcidSite {
      seq_id :: Int,
      aa :: AminoAcid,
      coords :: Point, 
      side_chain_pos :: (Point, Point) } 
         -- (Ca position, side chain atom centroid)
         --    centroid inclusive of Ca position
   deriving 
      (Show)

aggregate_pipe :: [AtomSite] -> [AminoAcidSite]
aggregate_pipe = convert_atoms . group_atoms

-- break records based on amino acid id number
group_atoms :: [AtomSite] -> [[AtomSite]]
group_atoms (a:as) = takeWhile (\x -> (aa_id x) == (aa_id a)) as :
   (group_atoms $ dropWhile (\x -> (aa_id x) == (aa_id a)) as)
group_atoms [] = []

-- converts grouped atom sites into amino acids
convert_atoms :: [[AtomSite]] -> [AminoAcidSite]
convert_atoms = map (to_amino_acid_site)

-- aggregate sublist of atoms relating to a single amino acid with an
--    average coordinate 
to_amino_acid_site :: [AtomSite] -> AminoAcidSite
to_amino_acid_site (a:as) = AminoAcidSite {
   seq_id = aa_id a,
   aa = aa_type a,
   coords = mean_pos $ get_points (a:as),
   side_chain_pos = compute_sc_pos (a:as) }

get_points :: [AtomSite] -> [Point]
get_points = map coord

compute_sc_pos :: [AtomSite] -> (Point, Point)
compute_sc_pos as = (get_ca_pt as, mean_pos . get_points $ prep_sc as)

prep_sc :: [AtomSite] -> [AtomSite]
prep_sc = filter (\x -> not $ (a_type x) `elem` ["N","C","O"])

get_ca_pt :: [AtomSite] -> Point
get_ca_pt as =
   case L.find (\a -> "CA" == a_type a) as of
      Nothing -> error "SCORING ERROR: alpha carbon data not avaliable"
      Just a -> coord a

