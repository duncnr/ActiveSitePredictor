-- Score.hs has 3 (hopefully 4) functions. 
--    metric 1 (1m) -- scores the individual amino acids
--       metric 3 ("draw" surface?)
--       metric 4 (process vector)
--    metric 2 (2m) scores nearby amino acids in common 
--       metric 4 (4m) score geometrically viable catalyic centers
--    metric 3 (3m) scores pockets and clefts where active site are more often found 
--

module Data.Score where

import Data.Parser (AminoAcid(..))
import Data.Aggregate
import Data.Space3D

import Data.List (delete, foldl', sortOn, (\\))
import Data.Ord (Down(..))

import Control.Exception (evaluate)
import System.IO (hFlush, stdout)

-- (score, aa_site, [neighbors])
type Scored = (Double, AminoAcidSite, Neighbors)

type Neighbors = [AminoAcidSite]

type Motif = (Double, [AminoAcid])

------------------------------------------------------------
-- use this to debug
score_pipe_debug :: Int -> [AminoAcidSite] -> IO [AminoAcidSite]
score_pipe_debug t as = do
   s1 <- debug_stage "init_list" $
      init_list as as

   s2 <- debug_stage "find_motifs" $
      find_motifs s1

   s3 <- debug_stage "geom_comp" $
      geom_comp s2

   s4 <- debug_stage "regional_scores" $
      regional_scores 3.5 s3

   s5 <- debug_stage "find_actsite" $
      find_actsite t s4

   return $ map (\(_,a,_) -> a) s5

debug_stage :: String -> [Scored] -> IO [Scored]
debug_stage name ss = do
   putStrLn $ "Beginning: " ++ name
   hFlush stdout

   n <- evaluate $ length ss

   ns <- evaluate $
      sum [ length neighbors | (_,_,neighbors) <- ss ]

   total <- evaluate $
      foldl' (\acc (s,_,_) -> acc + s) 0 ss

   invalid <- evaluate $
      length [ s | (s,_,_) <- ss,
                   isNaN s || isInfinite s ]

   putStrLn $ "Residues: " ++ show n
   putStrLn $ "Neighbors: " ++ show ns
   putStrLn $ "Total score: " ++ show total
   putStrLn $ "Invalid scores: " ++ show invalid

   putStrLn $ "Completed: " ++ name
   hFlush stdout

   return ss
----------------------------------------------------------

score_pipe :: Int -> [AminoAcidSite] -> [AminoAcidSite]
score_pipe t as = score t . geom_comp . find_motifs $ init_list as as

init_list :: [AminoAcidSite] -> [AminoAcidSite] -> [Scored]
init_list (a:as) check = 
   (m1 (aa a), a, find_neighbors (coords a) check) : init_list as check
init_list [] _ = []

m1 :: AminoAcid -> Double
m1 = (/ propensity H) . propensity 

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
propensity _ = 0.1

-- should make neighborhood distance configurable
--    7.0 = neighborhood distance, how many other amino acid centroids
--    are within this distance
--    distance is in units of Angstroms
find_neighbors :: Point -> Neighbors -> Neighbors
find_neighbors p = filter nearby
   where
      nearby a = 
         let d = euclidean_dist p (coords a)
         in d > 0 && d <= 7.5

-- m2
find_motifs :: [Scored] -> [Scored]
find_motifs ((s,a,n):as) = 
   (s * score_motifs a n, a, n) : find_motifs as 
find_motifs [] = []

score_motifs :: AminoAcidSite -> Neighbors -> Double
score_motifs a n = m2 (map aa n) (possible_motifs $ aa a) 

possible_motifs :: AminoAcid -> [Motif] 
possible_motifs a = [ (s, delete a m) | (s,m) <- motifs, a `elem` m ]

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
m2 as ms = 1 + sum [ s | (s,m) <- ms, is_subset m as ]
   where 
      is_subset :: Eq a => [a] -> [a] -> Bool
      is_subset sub set = null (sub \\ set)

-- m3 :: iDk??!

-- m4
geom_comp :: [Scored] -> [Scored]
geom_comp = map (\(s,a,n) -> (s * score_neighbors a n, a, n))

score_neighbors :: AminoAcidSite -> Neighbors -> Double
score_neighbors a n = sum [ score_arrangement a s | s <- n ]

score_arrangement :: AminoAcidSite -> AminoAcidSite -> Double
score_arrangement a n = 1.0 / sd * dir_comp a n
   where 
      sd = max 0.1 . magnitude $ side_dist a n

dir_comp :: AminoAcidSite -> AminoAcidSite -> Double
dir_comp a n = max 0 q1 * max 0 q2
   where
      q1 = dot_product (side_direction a) sd
      q2 = dot_product (side_direction n) $ scale_point sd (-1)

      sd = normalize $ side_dist a n

side_dist :: AminoAcidSite -> AminoAcidSite -> Point
side_dist a b = sub_points (side_centroid b) (side_centroid a)

side_direction :: AminoAcidSite -> Point
side_direction = normalize . side_vector

side_vector :: AminoAcidSite -> Point
side_vector a = sub_points (side_centroid a) (alpha_carbon a)

side_centroid :: AminoAcidSite -> Point
side_centroid = snd . side_chain_pos

alpha_carbon :: AminoAcidSite -> Point
alpha_carbon = fst . side_chain_pos

-- score function
score :: Int -> [Scored] -> [AminoAcidSite]
score t = map (\(_,a,_) -> a) . find_actsite t . regional_scores 3.5

regional_scores :: Double -> [Scored] -> [Scored]
regional_scores h ss = [ (density h (coords a) ss, a, ns) | (_,a,ns) <- ss ]

density :: Double -> Point -> [Scored] -> Double
density h p = foldl' accum 0
   where
      accum acc (s,a,_)
         | d > 4 * h = acc
         | otherwise = acc + s * kernel d
         where 
            d = euclidean_dist p (coords a)

      kernel d = exp (- (d * d) / (2 * h * h))

find_actsite :: Int -> [Scored] -> [Scored]
find_actsite t = sortOn p2 . set_active t . sortOn p1
   where
      p1 = (\(s,_,_) -> Down s)
      p2 = (\(_,a,_) -> seq_id a)

set_active :: Int -> [Scored] -> [Scored]
set_active t ((s,a,n):as) 
   | t /= 0 = (s, flag_point a, n) : set_active (t - 1) as
   | otherwise = (s,a,n) : as
   where
      flag_point e = e { coords = (coords e) { af = True } }
set_active _ [] = []
