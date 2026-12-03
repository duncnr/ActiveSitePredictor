{-# LANGUAGE OverloadedStrings #-}

module Data.Parser 
   (AtomSite(..), AminoAcid(..), parser_pipe)
   where

------------------------------------------
-- TODO: add edge case error raising    --
------------------------------------------

import Data.Space3D
import qualified Data.ByteString.Lazy.Char8 as BSlc
import Data.Char
import Text.Read (readMaybe)

data AtomSite = 
   AtomSite {
      a_type :: !String,
      aa_id :: !Int,
      aa_type :: !AminoAcid,
      coord :: !Point }
   deriving 
      (Show)

newtype Error = Error String
   deriving
      (Show)

data CIF_Token = 
   ArtifactID Int | Coord Double | CIF_AminoAcid AminoAcid | CIF_Atom String
   deriving
      (Show)

data AminoAcid = 
   A | R | N | D | C | E | Q | G | H | I | L | K | M | F | P | S | T | W | Y | V
   deriving
      (Show, Eq)

-- pipeline function 
-- parserPipe :: BSlc.ByteString -> [Either Error Atom_Site]
parser_pipe :: BSlc.ByteString -> [AtomSite]
parser_pipe = check_structure . get_structure . 
   check_parse_lines . parse_lines . break_lines . trim_cif

-- break lines of cif file
--    atom spatial arrangement lines take the form 
--    ATOM/HETATM A_ID A_TYPE ... AA_TYPE AA_ID ... COORDS (X,Y,Z) ...
trim_cif :: BSlc.ByteString -> ([Int],[BSlc.ByteString])
trim_cif = get_headers_atoms . get_table . BSlc.lines

get_table :: [BSlc.ByteString] -> [BSlc.ByteString]
get_table = takeWhile pred2 . dropWhile pred1   
   where
      pred1 = (/= "_atom_site.group_PDB") . 
         BSlc.dropWhileEnd isSpace .
         BSlc.dropWhile isSpace 

      pred2 = (/= "#") . 
         BSlc.dropWhileEnd isSpace . 
         BSlc.dropWhile isSpace
      
get_headers_atoms :: [BSlc.ByteString] -> ([Int],[BSlc.ByteString])
get_headers_atoms = index_headers . break (\x -> "ATOM" == BSlc.take 4 x)

index_headers :: 
   ([BSlc.ByteString],[BSlc.ByteString]) -> ([Int],[BSlc.ByteString])
index_headers (hs,as) = ([ x | (h,x) <- zip hs [0..],
   dwe h == "_atom_site.group_PDB" || -- 0
   dwe h == "_atom_site.label_atom_id" || -- 3
   dwe h == "_atom_site.label_comp_id" || -- 5
   dwe h == "_atom_site.label_seq_id" || -- 8
   dwe h == "_atom_site.Cartn_x" || -- 10
   dwe h == "_atom_site.Cartn_y" || -- 11
   dwe h == "_atom_site.Cartn_z"], as) -- 12
   where
      dwe = BSlc.dropWhileEnd isSpace . BSlc.dropWhile isSpace

-- break lines into consumable chunks
break_lines :: ([Int],[BSlc.ByteString]) -> [[(Int, BSlc.ByteString)]]
break_lines (hs,es) = map (break_entry hs) es

break_entry :: [Int] -> BSlc.ByteString -> [(Int, BSlc.ByteString)]
break_entry hs e = clean_entry [ y | (x,y) <- zip [0..] (BSlc.words e), 
   x `elem` hs ]

clean_entry :: [BSlc.ByteString] -> [(Int, BSlc.ByteString)]
clean_entry = zip [0..] 

-- itemize/classify tokens 
check_parse_lines :: [[Either Error CIF_Token]] -> [[CIF_Token]]
check_parse_lines = map check_inner_parse
   where
      check_inner_parse :: [Either Error CIF_Token] -> [CIF_Token]
      check_inner_parse (x:s) = case x of 
         Left (Error x) -> error ("Error: " ++ x)
         Right t -> t : check_inner_parse s
      check_inner_parse [] = []

parse_lines :: [[(Int, BSlc.ByteString)]] -> [[Either Error CIF_Token]]
parse_lines (o:os) = unpack_line o : parse_lines os
parse_lines [] = []

unpack_line :: [(Int, BSlc.ByteString)] -> [Either Error CIF_Token]
unpack_line ((i,e):es) 
   | BSlc.unpack e == "HETATM" = []
   | i == 0 = unpack_line es
   | otherwise = lex_tokens i (BSlc.unpack e) : unpack_line es
unpack_line [] = []

lex_tokens :: Int -> String -> Either Error CIF_Token
lex_tokens i d 
   | i == 1 = Right (CIF_Atom d)
   | i == 2 = case to_amino_acid d of
      Left x -> Left x
      Right aa -> Right (CIF_AminoAcid aa)
   | i == 3 = case to_int d of
      Left x -> Left x
      Right id -> Right (ArtifactID id)
   | i `elem` [4..6] = case to_coord d of
      Left x -> Left x
      Right c -> Right (Coord c)
   | otherwise = Left (Error $ "unkown or invalid token: " ++ d)

to_int :: String -> Either Error Int
to_int s = case readMaybe s of
   Nothing -> Left (Error $ "cannot convert string to ID: " ++ s)
   Just x -> Right x

to_coord :: String -> Either Error Double
to_coord s = case readMaybe s of
   Nothing -> Left (Error $ "cannot convert string to Coordinate: " ++ s)
   Just x -> Right x

to_amino_acid :: String -> Either Error AminoAcid
to_amino_acid aa
   | aa == "ALA" = Right A
   | aa == "ARG" = Right R
   | aa == "ASP" = Right D
   | aa == "ASN" = Right N
   | aa == "CYS" = Right C
   | aa == "GLU" = Right E
   | aa == "GLN" = Right Q
   | aa == "GLY" = Right G
   | aa == "HIS" = Right H
   | aa == "ILE" = Right I
   | aa == "LEU" = Right L
   | aa == "LYS" = Right K
   | aa == "MET" = Right M
   | aa == "PHE" = Right F
   | aa == "PRO" = Right P
   | aa == "SER" = Right S
   | aa == "THR" = Right T
   | aa == "TRP" = Right W
   | aa == "TYR" = Right Y
   | aa == "VAL" = Right V
   | otherwise = Left (Error $ "unknown or invalid amino acid: " ++ aa)

-- use tokens to construct atomsites
check_structure :: [Either Error AtomSite] -> [AtomSite]
check_structure (a:as) = case a of
   Left (Error x) -> error ("ERROR: " ++ x)
   Right s -> s : check_structure as
check_structure [] = []

get_structure :: [[CIF_Token]] -> [Either Error AtomSite]
get_structure (t:ts) 
   | null t = get_structure ts
   | otherwise = construct_atom_site t : get_structure ts
get_structure [] = []

construct_atom_site :: [CIF_Token] -> Either Error AtomSite
construct_atom_site 
   (CIF_Atom (a_t):
   CIF_AminoAcid (aa_t):
   ArtifactID (aa_id):
   Coord (x):
   Coord (y):
   Coord (z):[]) = Right (AtomSite {
      a_type = a_t,
      aa_id = aa_id,
      aa_type = aa_t,
      coord = init_point x y z })
construct_atom_site as = Left (Error $
   "not enough or too many artifacts to parse: " ++ show (length as) ++
   "\nartifacts:\n" ++ show as)

