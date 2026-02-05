-- phpMyAdmin SQL Dump
-- version 4.1.14
-- http://www.phpmyadmin.net
--
-- Client :  127.0.0.1
-- Généré le :  Jeu 05 Février 2026 à 18:44
-- Version du serveur :  5.6.17
-- Version de PHP :  5.5.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;

--
-- Base de données :  `expensetrack`
--

-- --------------------------------------------------------

--
-- Structure de la table `alert_budget`
--

CREATE TABLE IF NOT EXISTS `alert_budget` (
  `id` int(20) NOT NULL AUTO_INCREMENT,
  `alert_date` date NOT NULL,
  `exces_montant` double NOT NULL,
  `budget_id` int(20) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 AUTO_INCREMENT=1 ;

-- --------------------------------------------------------

--
-- Structure de la table `budgets`
--

CREATE TABLE IF NOT EXISTS `budgets` (
  `id` int(20) NOT NULL AUTO_INCREMENT,
  `mois` date NOT NULL,
  `montant_limit` int(11) NOT NULL,
  `category_id` int(20) NOT NULL,
  `user_id` int(20) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB  DEFAULT CHARSET=utf8mb4 AUTO_INCREMENT=3 ;

--
-- Contenu de la table `budgets`
--

INSERT INTO `budgets` (`id`, `mois`, `montant_limit`, `category_id`, `user_id`) VALUES
(1, '2026-02-01', 10000, 2, 1),
(2, '2026-02-01', 25000, 4, 1);

-- --------------------------------------------------------

--
-- Structure de la table `categories`
--

CREATE TABLE IF NOT EXISTS `categories` (
  `id` int(20) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `user_id` int(20) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB  DEFAULT CHARSET=utf8mb4 AUTO_INCREMENT=14 ;

--
-- Contenu de la table `categories`
--

INSERT INTO `categories` (`id`, `name`, `user_id`) VALUES
(2, 'Transport', 1),
(3, 'Courses', 1),
(4, 'Loyers', 1),
(5, 'Loisirs', 1),
(11, 'Freelance', 1),
(12, 'Salaire', 1),
(13, 'Autres', 1);

-- --------------------------------------------------------

--
-- Structure de la table `transactions`
--

CREATE TABLE IF NOT EXISTS `transactions` (
  `id` int(20) NOT NULL AUTO_INCREMENT,
  `date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `montant` double NOT NULL,
  `description` varchar(120) NOT NULL,
  `type` varchar(20) NOT NULL,
  `category_id` int(20) DEFAULT NULL,
  `user_id` int(20) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB  DEFAULT CHARSET=utf8mb4 AUTO_INCREMENT=12 ;

--
-- Contenu de la table `transactions`
--

INSERT INTO `transactions` (`id`, `date`, `montant`, `description`, `type`, `category_id`, `user_id`) VALUES
(1, '2026-01-30 14:02:52', 1000, 'Depart pour le travail', 'DEBIT', 2, 1),
(5, '2026-01-27 23:00:00', 2000, 'Transport DLA-AKWA', 'DEBIT', 2, 1),
(6, '2026-01-26 23:00:00', 25000, 'Paiement loyers', 'DEBIT', 4, 1),
(7, '2026-01-31 23:30:46', 5000, 'Transfert pour le projet devapp', 'CREDIT', 11, 1),
(9, '2026-02-01 02:39:20', 250000, 'Salaire de janvier FlyGabon', 'CREDIT', 12, 1),
(10, '2026-02-05 13:18:44', 100000, 'Tontine du mois de fevrier', 'DEBIT', 13, 1);

-- --------------------------------------------------------

--
-- Structure de la table `users`
--

CREATE TABLE IF NOT EXISTS `users` (
  `id` int(20) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `email` varchar(50) NOT NULL,
  `password` varchar(120) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`,`email`)
) ENGINE=InnoDB  DEFAULT CHARSET=utf8mb4 AUTO_INCREMENT=3 ;

--
-- Contenu de la table `users`
--

INSERT INTO `users` (`id`, `username`, `email`, `password`) VALUES
(1, 'christ', 'christ@example.com', '123456'),
(2, 'Bryan', 'bryan@example.com', '123456');

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
