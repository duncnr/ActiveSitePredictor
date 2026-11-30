module Data.Aggregate
   (AminoAcidSite(..), aggregate_pipe)
   where

import Data.Space3D
import Data.Parser (AtomSite(..), AminoAcid(..))

data AminoAcidSite = 
   AminoAcidSite {
      seq_id :: Int,
      aa :: AminoAcid,
      coords :: Point, 
      side_chain_pos :: Point }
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
--    average coordinate and added amino acid property
to_amino_acid_site :: [AtomSite] -> AminoAcidSite
to_amino_acid_site (a:as) = AminoAcidSite {
   seq_id = aa_id a,
   aa = aa_type a,
   coords = mean_pos $ get_points (a:as),
   side_chain_pos = compute_sc_pos (a:as) }

get_points :: [AtomSite] -> [Point]
get_points = map coord

mean_pos :: [Point] -> Point
mean_pos ps = scale_point total (1.0 / n)
   where 
      total = foldl add_points (Point 0 0 0) ps
      n = fromIntegral (length ps)

add_points :: Point -> Point -> Point
add_points (Point x1 y1 z1) (Point x2 y2 z2) =
   Point (x1 + x2) (y1 + y2) (z1 + z2)

scale_point :: Point -> Double -> Point
scale_point (Point x y z) s = Point (s * x) (s * y) (s * z)

compute_sc_pos :: [AtomSite] -> Point
compute_sc_pos = mean_pos . get_points . prep_sc

prep_sc :: [AtomSite] -> [AtomSite]
prep_sc = filter (\x -> not $ (a_type x) `elem` ["N","C","O"])

