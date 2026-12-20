import '../models/badge.dart';
import '../models/game_level.dart';
import '../models/mission.dart';
import '../models/problem.dart';

const badges = <Badge>[
  Badge(
      id: 'addition_explorer',
      name: 'Addition Explorer',
      emoji: '🌟',
      description: 'Completed an introductory addition mission.'),
  Badge(
      id: 'picture_solver',
      name: 'Picture Solver',
      emoji: '👀',
      description: 'Solved addition using picture representations.'),
  Badge(
      id: 'super_listener',
      name: 'Super Listener',
      emoji: '🎧',
      description: 'Worked with an orally presented problem.'),
  Badge(
      id: 'math_builder',
      name: 'Math Builder',
      emoji: '🧩',
      description: 'Represented addition with objects.'),
  Badge(
      id: 'problem_solver',
      name: 'Problem Solver',
      emoji: '🏅',
      description: 'Solved addition problems with larger sums.'),
  Badge(
      id: 'rainbow_solver',
      name: 'Rainbow Problem-Solver',
      emoji: '🌈',
      description: 'Connected story, picture, and equation.'),
  Badge(
      id: 'math_mission_master',
      name: 'Math Mission Master',
      emoji: '🏆',
      description: 'Completed the final Math Castle challenge.'),
];

List<GameLevel> buildLevels() {
  Mission m(String id, String title, String icon, String desc, int a, int b,
      String emoji, String object, String badge) {
    return Mission(
      id: id,
      title: title,
      icon: icon,
      description: desc,
      problem: MathProblem(
        firstNumber: a,
        secondNumber: b,
        objectEmoji: emoji,
        objectName: object,
        context: title,
      ),
      badgeId: badge,
    );
  }

  return [
    GameLevel(
      number: 1,
      title: 'START YOUR ADVENTURE',
      goal: 'Understand that addition means putting groups together',
      missions: [
        m('l1_cooking', 'Cooking Time', '🍳', 'Add vegetables to a soup.', 2, 3,
            '🍓', 'vegetables', 'addition_explorer'),
        m('l1_car', 'Car Ride', '🚗', 'Put passengers into a car.', 3, 2, '🧒',
            'passengers', 'addition_explorer'),
        m('l1_pet', 'Pet Care', '🐶', 'Give toys to a puppy.', 4, 3, '🦴',
            'toys', 'addition_explorer'),
        m('l1_build', 'Build My House', '🧱', 'Combine building blocks.', 3, 4,
            '🧱', 'blocks', 'addition_explorer'),
        m('l1_toy', 'Toy Room', '🧸', 'Put toys together.', 2, 4, '🧸', 'toys',
            'addition_explorer'),
      ],
    ),
    GameLevel(
      number: 2,
      title: 'PICTURE WORLD',
      goal: 'Solve addition problems using pictures',
      missions: [
        m('l2_pizza', 'Pizza Shop', '🍕', 'Add toppings.', 4, 3, '🍕',
            'toppings', 'picture_solver'),
        m('l2_fruit', 'Fruit Market', '🍎', 'Add fruits.', 4, 3, '🍎', 'fruits',
            'picture_solver'),
        m('l2_garage', 'Car Garage', '🚗', 'Add cars.', 3, 4, '🚗', 'cars',
            'picture_solver'),
        m('l2_game', 'Game Shop', '🎮', 'Add coins.', 5, 2, '🪙', 'coins',
            'picture_solver'),
        m('l2_pet', 'Pet Shop', '🐱', 'Add toys.', 2, 5, '🧸', 'toys',
            'picture_solver'),
        m('l2_home', 'Home', '🏠', 'Add household objects.', 3, 3, '🏠',
            'objects', 'picture_solver'),
      ],
    ),
    GameLevel(
      number: 3,
      title: 'LISTEN & FIND',
      goal: 'Understand orally presented problems',
      missions: [
        m('l3_bus', 'Car Mission', '🚗', 'Listen and solve.', 5, 2, '🧒',
            'children', 'super_listener'),
        m('l3_cook', 'Cooking Mission', '🍳', 'Listen and solve.', 4, 4, '🍎',
            'apples', 'super_listener'),
        m('l3_pet', 'Pet Mission', '🐶', 'Listen and solve.', 3, 5, '🦴',
            'treats', 'super_listener'),
        m('l3_space', 'Space Mission', '🚀', 'Listen and solve.', 6, 3, '⭐',
            'stars', 'super_listener'),
        m('l3_school', 'School Mission', '🏫', 'Listen and solve.', 4, 2, '📚',
            'books', 'super_listener'),
        m('l3_market', 'Market Mission', '🛍️', 'Listen and solve.', 5, 4, '🍎',
            'fruits', 'super_listener'),
      ],
    ),
    GameLevel(
      number: 4,
      title: 'BUILD & SOLVE',
      goal: 'Represent addition using manipulatives',
      missions: [
        m('l4_house', 'Build a House', '🧱', 'Combine building blocks.', 6, 4,
            '🧱', 'blocks', 'math_builder'),
        m('l4_garage', 'Build a Garage', '🚗', 'Build with cars.', 5, 5, '🚗',
            'cars', 'math_builder'),
        m('l4_meal', 'Cook a Meal', '🍳', 'Combine ingredients.', 4, 6, '🍎',
            'ingredients', 'math_builder'),
        m('l4_garden', 'Build a Garden', '🌳', 'Combine flowers.', 3, 7, '🌸',
            'flowers', 'math_builder'),
        m('l4_city', 'Build a City', '🏙️', 'Combine buildings.', 5, 4, '🏠',
            'buildings', 'math_builder'),
        m('l4_space', 'Build a Space Station', '🚀', 'Combine supplies.', 6, 3,
            '⭐', 'supplies', 'math_builder'),
      ],
    ),
    GameLevel(
      number: 5,
      title: 'CHOOSE YOUR CHALLENGE',
      goal: 'Solve addition problems with sums from 10–15',
      missions: [
        m('l5_race', 'Car Race', '🏎️', 'Collect passengers.', 7, 5, '🧒',
            'passengers', 'problem_solver'),
        m('l5_food', 'Food Truck', '🍔', 'Prepare orders.', 8, 4, '🍎',
            'ingredients', 'problem_solver'),
        m('l5_rescue', 'Pet Rescue', '🐶', 'Collect treats.', 7, 6, '🦴',
            'treats', 'problem_solver'),
        m('l5_shop', 'Shopping Challenge', '🛍️', 'Combine basket items.', 6, 5,
            '🎁', 'items', 'problem_solver'),
        m('l5_coins', 'Coin Quest', '🎮', 'Collect game coins.', 7, 5, '🪙',
            'coins', 'problem_solver'),
        m('l5_space', 'Space Supply', '🚀', 'Collect supplies.', 8, 5, '⭐',
            'supplies', 'problem_solver'),
      ],
    ),
    GameLevel(
      number: 6,
      title: 'RAINBOW ADVENTURE',
      goal: 'Connect the story, picture, and equation',
      missions: [
        m(
            'l6_city',
            'City Mission',
            '🏙️',
            'Identify what is known, added, and found.',
            8,
            6,
            '🚗',
            'cars',
            'rainbow_solver'),
        m('l6_nature', 'Nature Mission', '🌳', 'Connect story to objects.', 7,
            5, '🦋', 'butterflies', 'rainbow_solver'),
        m('l6_space', 'Space Mission', '🚀', 'Connect story to equation.', 8, 6,
            '⭐', 'stars', 'rainbow_solver'),
        m('l6_game', 'Game World', '🎮', 'Connect story to equation.', 6, 7,
            '🪙', 'coins', 'rainbow_solver'),
      ],
    ),
    GameLevel(
      number: 7,
      title: 'MATH BOSS ADVENTURE',
      goal: 'Independently solve addition problems with sums up to 20',
      missions: [
        m('l7_race', 'Racing Mission', '🚗', '9 cars + 7 cars = ?', 9, 7, '🚗',
            'cars', 'problem_solver'),
        m('l7_cook', 'Cooking Mission', '🍳', '8 apples + 5 apples = ?', 8, 5,
            '🍎', 'apples', 'problem_solver'),
        m('l7_pet', 'Pet Mission', '🐶', '7 treats + 8 treats = ?', 7, 8, '🦴',
            'treats', 'problem_solver'),
        m('l7_game', 'Gaming Mission', '🎮', '9 coins + 6 coins = ?', 9, 6,
            '🪙', 'coins', 'problem_solver'),
        m('l7_build', 'Building Mission', '🧱', '8 blocks + 8 blocks = ?', 8, 8,
            '🧱', 'blocks', 'problem_solver'),
        m('l7_space', 'Space Mission', '🚀', '9 stars + 9 stars = ?', 9, 9, '⭐',
            'stars', 'problem_solver'),
      ],
    ),
    const GameLevel(
      number: 8,
      title: 'BUILD YOUR OWN WORLD',
      goal: 'Apply the competency independently',
      missions: [],
    ),
  ];
}
