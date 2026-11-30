-- Score.hs has 3 (hopefully 4) functions. 
--    metric 1 (1m) -- scores the individual amino acids
--       metric 3 ("draw" surface?)
--       metric 4 (process vector)
--    metric 2 (2m) scores nearby amino acids in common 
--       metric 4 (4m) score geometrically viable catalyic centers
--    metric 3 (3m) scores pockets and clefts where active site are more often found 
--

module Score.hs where

import Data.Aggregate

data Scored = (Double, AminoAcidSite, [(AminoAcid, Point)])

data Point = (Double, Double, Double)

data Motif = (Double, [AminoAcid])

pipeline :: [AminoAcidSite] -> [Scored]
pipeline as = find_motifs $ init_list as as

init_list :: [AminoAcidSite] -> [AminoAcidSite] -> [Scored]
init_list (a:as) check = 
   (m1 (aa a), a, find_neighbors (coords a) check) :
   init_list as check
init_list [] _ = []

m1 :: AminoAcid -> Double
m1 = log . 1 + propensity 

propensity :: AminoAcid -> Double
propensity H = 8.2
propensity C = 4.6
propensity D = 3.0
propensity E = 2.0
propensity R = 1.8
propensity Y = 1.8
propensity K = 1.7
propensity W = 1.0
propensity S = 0.9
propensity N = 0.9
propensity T = 0.6
propensity Q = 0.5
propensity F = 0.4
propensity M = 0.2
propensity _ = 0.0

find_neighbors :: Point -> [AminoAcidSite] -> [(AminoAcid, Point)]
find_neighbors p = 
   map (\a -> (aa a, coord a)) . filter (3.5 > euclidean_dist p . coords)

euclidean_dist :: Point -> Point -> Double
euclidean_dist (x1, y1, z1) (x2, y2, z2) =
   sqrt $ (x2 - x1) ^ 2 + (y2 - y1) ^ 2 + (z2 - z1) ^ 2

find_motifs :: [Scored] -> [Scored]
find_motifs ((s,a,n):as) = (s * (1 + score_motifs a n), a, n) : find_motifs as 

score_motifs :: AminoAcidSite -> [(AminoAcid, Point)] -> Double
score_motifs a n = m2 (map fst n) (possible_motifs $ aa a) 

possible_motifs :: AminoAcid -> [Motif] 
possible_motifs a = [ (s, remove a m) | (s,m) <- motifs, a `elem` m ]
   where
      remove :: a -> [a] -> [a]
      remove t (a:as)
         | t == a = as
         | t /= a = a : remove t as
      remove _ [] = []

motifs :: [Motif]
motifs = 
   [(1.00, [S,H,D]),
   (0.90, [S,H,E]),
   (1.00, [C,H,N]),
   (0.90, [C,H,D]),
   (0.65, [D,D]),
   (0.55, [E,E]),
   (0.45, [H,H,H]),
   (0.45, [H,D,H]),
   (0.35, [K,Y])]

m2 :: [AminoAcid] -> [Motif] -> Double
m2 as ms = sum [ s | (s,m) <- ms, is_subset as m ]
   where 
      is_subset :: [a] -> [a] -> Bool
      is_subset set sub = all (`elem` set) sub

-- m3 :: iDk??!

