/*
 This file is part of rubik_2^3
 Copyright (C) 2007-2026 Alejandro Lorca <alelorca@yahoo.es>
 
 rubik_2^3 is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.
 
 rubik_2^3 is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.
 
 You should have received a copy of the GNU General Public License
 along with rubik_2^3.  If not, see <http://www.gnu.org/licenses/>.
*/

// Finds a shortest solution of one given position. It is independent from
// the generation of the whole table in run_rubik.cpp

#include "run_rubik.h"
using namespace std;

// Where a position comes from in the search
struct Step{
  int parent; // permutation_id of the previous position
  ind move; // generator (1 to 9) that links both
};
typedef map<int, Step> arraystep;
typedef vector<ind_v> arrayperm;

/*
************************************************************************
*                                                                      *
* notation_to_perm function                                            *
*                                                                      *
************************************************************************
*/
ind_v notation_to_perm(const string& notation){
  // This is the inverse of perm_to_notation. The stickers which are not
  // written stay in their place. Throws invalid_argument if it is wrong
  ind_v next(24);
  vector<bool> used(24,false);
  for (ind_v::size_type i = 0; i != next.size(); i++) next[i] = i;
  if ( notation == "E" ) return next;

  bool open = false;
  ind_v cycle;
  for (string::size_type i = 0; i != notation.size(); i++){
    const char c = notation[i];
    if ( c == ' ' ) continue;
    if ( c == '(' && !open ){
      open = true;
      cycle.clear();
    } else if ( c == ')' && open && !cycle.empty() ){
      open = false;
      for (ind_v::size_type j = 0; j != cycle.size(); j++){
	next[cycle[j]] = cycle[(j+1)%cycle.size()];
      }
    } else if ( c >= 'a' && c <= 'x' && open ){
      if ( used[c-'a'] ){
	throw invalid_argument(string("sticker ")+c+" is repeated");
      }
      used[c-'a'] = true;
      cycle.push_back(c-'a');
    } else {
      throw invalid_argument(string("unexpected '")+c
			     +"', write cycles of the letters a to x like (abcd)(itnw)(jqox)");
    }
  }
  if ( open ) throw invalid_argument("a parenthesis is not closed");
  return perm_inverse(next);
}
/*
************************************************************************
*                                                                      *
* check_position function                                              *
*                                                                      *
************************************************************************
*/
void check_position(const ind_v& p){
  // Throws invalid_argument if the turns cannot reach the position
  const ind reference[3] = {4,12,20}; // e,m,u
  for (int i = 0; i != 3; i++){
    if ( p[reference[i]] != reference[i] ){
      throw invalid_argument("the reference corner (e, m and u) cannot move");
    }
  }
  // The three stickers of a corner must stay together...
  ind_v corner(8,9);
  for (ind_v::size_type i = 0; i != p.size(); i++){
    const ind place = cublet_position(i), piece = cublet_position(p[i]);
    if ( corner[place] == 9 ) corner[place] = piece;
    if ( corner[place] != piece ){
      throw invalid_argument("the stickers of a corner are not together");
    }
  }
  // ...and in the same order around it
  if ( map_to_perm(perm_to_map(p)) != p ){
    throw invalid_argument("the stickers of a corner are in the wrong order");
  }
  // The twists of all the corners must cancel. Going around a corner, the
  // directions x,y,z appear in opposite order in neighbouring corners, so
  // the sense of the twist depends on the piece
  int twist = 0;
  for (ind i = 0; i != 8; i++){
    const ind c = corner[i];
    const bool even = ( c == 0 || c == 2 || c == 5 || c == 7 );
    twist += even ? facet_orientation(p[i]) : 3-facet_orientation(p[i]);
  }
  if ( twist%3 != 0 ){
    throw invalid_argument("a corner is twisted, no turns can solve it");
  }
}
/*
************************************************************************
*                                                                      *
* expand function                                                      *
*                                                                      *
************************************************************************
*/
bool expand(arrayperm& level, arraystep& seen, const arraystep& other,
	    const arrayperm& moves, int& meeting){
  // Replaces the level by the next one. Returns true as soon as it finds
  // a position already seen from the other side
  arrayperm next;
  for (arrayperm::const_iterator p = level.begin(); p != level.end(); p++){
    Step step;
    step.parent = perm_to_map(*p);
    for (arrayperm::size_type m = 0; m != moves.size(); m++){
      const ind_v q = perm_product(*p, moves[m]);
      const int id = perm_to_map(q);
      step.move = m+1;
      if ( seen.insert(make_pair(id, step)).second ){
	if ( other.count(id) ){
	  meeting = id;
	  return true;
	}
	next.push_back(q);
      }
    }
  }
  level.swap(next);
  return false;
}
/*
************************************************************************
*                                                                      *
* shortest_solution function                                           *
*                                                                      *
************************************************************************
*/
ind_v shortest_solution(const ind_v& position, const int& rot_stylecode){
  // Two searches level by level, one from the position and another one
  // backwards from the solved cube. While they have not met there is no
  // solution as short as the sum of both depths, so the first meeting
  // gives a shortest one. The moves are returned in the order to do them
  arrayfamcycle map_famcycle;
  arrayperm moves, inverses;
  for (ind id = 1; id != 3*rot_stylecode+1; id++){
    moves.push_back(fill_generator(id, map_famcycle).permutation);
    inverses.push_back(perm_inverse(moves.back()));
  }
  const ind_v solved = fill_identity(map_famcycle).permutation;
  ind_v solution;
  if ( position == solved ) return solution;

  const int start = perm_to_map(position), end = perm_to_map(solved);
  const Step none = {-1,0};
  arraystep seen_start, seen_end;
  seen_start[start] = none;
  seen_end[end] = none;
  arrayperm level_start(1,position), level_end(1,solved);
  int meeting = end;
  bool found = false;
  while ( !found ){
    // The smallest level goes first
    if ( level_start.size() <= level_end.size() ){
      found = expand(level_start, seen_start, seen_end, moves, meeting);
    } else {
      found = expand(level_end, seen_end, seen_start, inverses, meeting);
    }
  }
  for (int id = meeting; id != start; id = seen_start[id].parent){
    solution.insert(solution.begin(), seen_start[id].move);
  }
  for (int id = meeting; id != end; id = seen_end[id].parent){
    solution.push_back(seen_end[id].move);
  }
  return solution;
}
/*
************************************************************************
*                                                                      *
* solve_rubik function                                                 *
*                                                                      *
************************************************************************
*/
int solve_rubik(const string& rot_style, const string& notation){
  ind_v position;
  try {
    position = notation_to_perm(notation);
    check_position(position);
  } catch ( const invalid_argument& error ) {
    cerr << "[Error: " << error.what() << "]" << endl;
    return 1;
  }
  const int rot_stylecode = rot_style == "-s" ? 1 : rot_style == "-q" ? 2 : 3;
  const string name = rot_style == "-s" ? "single-direction quarter turn"
    : rot_style == "-q" ? "quarter turn" : "full turn";
  const string usual[9] = {"L'","F'","U'","L","F","U","L2","F2","U2"};
  const string cycles = perm_to_notation(position);

  const ind_v solution = shortest_solution(position, rot_stylecode);
  cout << "Position: " << ( cycles == "" ? "E" : cycles ) << endl;
  if ( solution.empty() ){
    cout << "It is already solved" << endl;
    return 0;
  }
  cout << "Shortest solution: " << solution.size() << " " << name
       << ( solution.size() == 1 ? "" : "s" ) << endl;
  for (ind_v::size_type i = 0; i != solution.size(); i++){
    cout.width(4);
    cout << i+1 << ". " << operation_to_sequence(ind_v(1,solution[i]))
	 << "  " << usual[solution[i]-1] << endl;
  }
  cout << "Turn_sequence (from right to left): "
       << operation_to_sequence(solution) << endl;
  return 0;
}
