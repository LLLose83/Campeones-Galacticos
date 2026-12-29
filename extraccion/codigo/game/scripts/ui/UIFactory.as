package ui
{
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   
   public class UIFactory
   {
      
      private static var _instance:UIFactory;
      
      private var _container:DisplayObjectContainer = null;
      
      private var _simpleTransition:UISimpleTransition = null;
      
      private var _LevelLoadingTransition:UILevelLoadingTransition = null;
      
      private var _mainMenu:UIMainMenu = null;
      
      private var _gameLost:UIGameLost = null;
      
      private var _gameWon:UIGameWon = null;
      
      private var _exit:UIExit = null;
      
      private var _map:UIMap = null;
      
      private var _teamSelection:UITeamSelection = null;
      
      private var _trainalien:UIAlienTraining = null;
      
      private var _buyConfirmation:UIBuyConfirmation = null;
      
      private var _noGold:UINoGoldScreen = null;
      
      private var _newGameWarning:UINewGameWarningScreen = null;
      
      private var _mapReward:UIMapReward = null;
      
      private var _tournamentSelection:UITournamentSelection = null;
      
      private var _fixture:UIFixture = null;
      
      private var _watchSelection:UIWatchSelectionScreen = null;
      
      private var _firstAlienSelection:UIFirstAlienSelection = null;
      
      private var _firstAlienConfirmation:UIFirstAlienConfirmation = null;
      
      private var _cardsScreen:UICardsScreen = null;
      
      private var _shopScreen:UIShop = null;
      
      private var _codeScreen:UICodeScreen = null;
      
      public function UIFactory(param1:SingletonBlocker)
      {
         super();
         if(param1 == null)
         {
            throw new Error("Public construction not allowed." + "Use GetInstance()");
         }
      }
      
      public static function get Instance() : UIFactory
      {
         if(!(UIFactory._instance is UIFactory))
         {
            UIFactory._instance = new UIFactory(new SingletonBlocker());
         }
         return _instance;
      }
      
      public function Initialize(param1:DisplayObjectContainer) : void
      {
         this._container = param1;
         MovieClip(MainApp.instance).tabChildren = false;
         this.Exit.Hide();
         this.Map.Hide();
         this.Shop.Hide();
         this.WatchSelection.Hide();
         this.FirstAlienSelection.Hide();
         this.FirstAlienConfirmation.Hide();
         this.TournamentSelection.Hide();
         this.CardsScreen.Hide();
         this.Fixture.Hide();
         this.GameLost.Hide();
         this.MainMenu.Hide();
         this.Code.Hide();
         this.MapReward.Hide();
         this.NewGameWarning.Hide();
         this.GameWon.Hide();
         this.AlienTraining.Hide();
         this.BuyConfirmation.Hide();
         this.NoGoldWarning.Hide();
         this.TeamSelection.Hide();
         this.LevelLoadingTransition.Hide();
         this.SimpleTransition.Hide();
         this.Shop.View.gotoAndStop(1);
         this.MapReward.View.gotoAndStop(1);
         this.Fixture.View.gotoAndStop(1);
         this.FirstAlienSelection.View.gotoAndStop(1);
         this.FirstAlienConfirmation.View.gotoAndStop(1);
         this.WatchSelection.View.gotoAndStop(1);
         this.TournamentSelection.View.gotoAndStop(1);
         this.MainMenu.View.gotoAndStop(1);
         this.Map.View.gotoAndStop(1);
         this.GameLost.View.gotoAndStop(1);
         this.GameWon.View.gotoAndStop(1);
         this.Exit.View.gotoAndStop(1);
         this.CardsScreen.View.gotoAndStop(1);
         this.AlienTraining.View.gotoAndStop(1);
         this.BuyConfirmation.View.gotoAndStop(1);
         this.NoGoldWarning.View.gotoAndStop(1);
         this.NewGameWarning.View.gotoAndStop(1);
         this.Code.View.gotoAndStop(1);
         this.LevelLoadingTransition.View.gotoAndStop(1);
         this.LevelLoadingTransition.HtmlText = "";
         this.LevelLoadingTransition.HtmlText2 = "";
         this.SimpleTransition.View.gotoAndStop(1);
         this.SimpleTransition.HtmlText = "";
         this.SimpleTransition.HtmlText2 = "";
         this.Shop.View.tabChildren = false;
         this.Fixture.View.tabChildren = false;
         this.MapReward.View.tabChildren = false;
         this.FirstAlienConfirmation.View.tabChildren = false;
         this.FirstAlienSelection.View.tabChildren = false;
         this.CardsScreen.View.tabChildren = false;
         this.MainMenu.View.tabChildren = false;
         this.TournamentSelection.View.tabChildren = false;
         this.WatchSelection.View.tabChildren = false;
         this.Map.View.tabChildren = false;
         this.GameLost.View.tabChildren = false;
         this.GameWon.View.tabChildren = false;
         this.Exit.View.tabChildren = false;
         this.LevelLoadingTransition.View.tabChildren = false;
         this.SimpleTransition.View.tabChildren = false;
         this.AlienTraining.View.tabChildren = false;
         this.BuyConfirmation.View.tabChildren = false;
         this.NoGoldWarning.View.tabChildren = false;
         this.NewGameWarning.View.tabChildren = false;
         this.Code.View.tabChildren = false;
      }
      
      public function get SimpleTransition() : UISimpleTransition
      {
         if(!(this._simpleTransition is UISimpleTransition))
         {
            this._simpleTransition = new UISimpleTransition(ExternalLoader.Instance.GetNewInstance("SimpleTransitionAsset","transitions.swf") as MovieClip);
            this._container.addChild(this._simpleTransition.View);
         }
         return this._simpleTransition;
      }
      
      public function get LevelLoadingTransition() : UILevelLoadingTransition
      {
         if(!(this._LevelLoadingTransition is UILevelLoadingTransition))
         {
            this._LevelLoadingTransition = new UILevelLoadingTransition(ExternalLoader.Instance.GetNewInstance("LevelLoadingTransitionAsset","transitions.swf") as MovieClip);
            this._container.addChild(this._LevelLoadingTransition.View);
         }
         return this._LevelLoadingTransition;
      }
      
      public function get MainMenu() : UIMainMenu
      {
         if(!(this._mainMenu is UIMainMenu))
         {
            this._mainMenu = new UIMainMenu(ExternalLoader.Instance.GetNewInstance("MainMenuAsset","splash.swf") as MovieClip);
            this._container.addChild(this._mainMenu.View);
         }
         return this._mainMenu;
      }
      
      public function get GameLost() : UIGameLost
      {
         if(!(this._gameLost is UIGameLost))
         {
            this._gameLost = new UIGameLost(ExternalLoader.Instance.GetNewInstance("GameLostScreenAsset","battlelostscreen.swf") as MovieClip);
            this._container.addChild(this._gameLost.View);
         }
         return this._gameLost;
      }
      
      public function get GameWon() : UIGameWon
      {
         if(!(this._gameWon is UIGameWon))
         {
            this._gameWon = new UIGameWon(ExternalLoader.Instance.GetNewInstance("BattleWonScreenAsset","battlewonscreen.swf") as MovieClip);
            this._container.addChild(this._gameWon.View);
         }
         return this._gameWon;
      }
      
      public function get Exit() : UIExit
      {
         if(!(this._exit is UIExit))
         {
            this._exit = new UIExit(ExternalLoader.Instance.GetNewInstance("ExitAsset","exit.swf") as MovieClip);
            this._container.addChild(this._exit.View);
         }
         return this._exit;
      }
      
      public function get Map() : UIMap
      {
         if(!(this._map is UIMap))
         {
            this._map = new UIMap(ExternalLoader.Instance.GetNewInstance("MapAsset","map.swf") as MovieClip);
            this._container.addChild(this._map.View);
         }
         return this._map;
      }
      
      public function get TeamSelection() : UITeamSelection
      {
         if(!(this._teamSelection is UITeamSelection))
         {
            this._teamSelection = new UITeamSelection(ExternalLoader.Instance.GetNewInstance("TeamSelectionScreenAsset","teamselectionscreen.swf") as MovieClip);
            this._container.addChild(this._teamSelection.View);
         }
         return this._teamSelection;
      }
      
      public function get AlienTraining() : UIAlienTraining
      {
         if(!(this._trainalien is UIAlienTraining))
         {
            this._trainalien = new UIAlienTraining(ExternalLoader.Instance.GetNewInstance("TrainAliensScreenAsset","trainaliensscreen.swf") as MovieClip);
            this._container.addChild(this._trainalien.View);
         }
         return this._trainalien;
      }
      
      public function get BuyConfirmation() : UIBuyConfirmation
      {
         if(!(this._buyConfirmation is UIBuyConfirmation))
         {
            this._buyConfirmation = new UIBuyConfirmation(ExternalLoader.Instance.GetNewInstance("BuyScreenAsset","buyscreen.swf") as MovieClip);
            this._container.addChild(this._buyConfirmation.View);
         }
         return this._buyConfirmation;
      }
      
      public function get NoGoldWarning() : UINoGoldScreen
      {
         if(!(this._noGold is UINoGoldScreen))
         {
            this._noGold = new UINoGoldScreen(ExternalLoader.Instance.GetNewInstance("NoGoldAsset","nogoldscreen.swf") as MovieClip);
            this._container.addChild(this._noGold.View);
         }
         return this._noGold;
      }
      
      public function get NewGameWarning() : UINewGameWarningScreen
      {
         if(!(this._newGameWarning is UINewGameWarningScreen))
         {
            this._newGameWarning = new UINewGameWarningScreen(ExternalLoader.Instance.GetNewInstance("NewGameWarningAsset","newgamewarningscreen.swf") as MovieClip);
            this._container.addChild(this._newGameWarning.View);
         }
         return this._newGameWarning;
      }
      
      public function get MapReward() : UIMapReward
      {
         if(!(this._mapReward is UIMapReward))
         {
            this._mapReward = new UIMapReward(ExternalLoader.Instance.GetNewInstance("MapRewardAsset","mapreward.swf") as MovieClip);
            this._container.addChild(this._mapReward.View);
         }
         return this._mapReward;
      }
      
      public function get TournamentSelection() : UITournamentSelection
      {
         if(!(this._tournamentSelection is UITournamentSelection))
         {
            this._tournamentSelection = new UITournamentSelection(ExternalLoader.Instance.GetNewInstance("TournamentSelectionAsset","tournamentselection.swf") as MovieClip);
            this._container.addChild(this._tournamentSelection.View);
         }
         return this._tournamentSelection;
      }
      
      public function get Fixture() : UIFixture
      {
         if(!(this._fixture is UIFixture))
         {
            this._fixture = new UIFixture(ExternalLoader.Instance.GetNewInstance("TournamentFixtureAsset","tournamentfixture.swf") as MovieClip);
            this._container.addChild(this._fixture.View);
         }
         return this._fixture;
      }
      
      public function get WatchSelection() : UIWatchSelectionScreen
      {
         if(!(this._watchSelection is UIWatchSelectionScreen))
         {
            this._watchSelection = new UIWatchSelectionScreen(ExternalLoader.Instance.GetNewInstance("WatchSelectionAsset","watchselectionscreen.swf") as MovieClip);
            this._container.addChild(this._watchSelection.View);
         }
         return this._watchSelection;
      }
      
      public function get FirstAlienSelection() : UIFirstAlienSelection
      {
         if(!(this._firstAlienSelection is UIFirstAlienSelection))
         {
            this._firstAlienSelection = new UIFirstAlienSelection(ExternalLoader.Instance.GetNewInstance("FirstAlienScreenAsset","firstalienscreen.swf") as MovieClip);
            this._container.addChild(this._firstAlienSelection.View);
         }
         return this._firstAlienSelection;
      }
      
      public function get FirstAlienConfirmation() : UIFirstAlienConfirmation
      {
         if(!(this._firstAlienConfirmation is UIFirstAlienConfirmation))
         {
            this._firstAlienConfirmation = new UIFirstAlienConfirmation(ExternalLoader.Instance.GetNewInstance("FirstAlienConfirmationAsset","firstalienconfirmation.swf") as MovieClip);
            this._container.addChild(this._firstAlienConfirmation.View);
         }
         return this._firstAlienConfirmation;
      }
      
      public function get CardsScreen() : UICardsScreen
      {
         if(!(this._cardsScreen is UICardsScreen))
         {
            this._cardsScreen = new UICardsScreen(ExternalLoader.Instance.GetNewInstance("TournamentCardsScreenAsset","tournamentcardsscreen.swf") as MovieClip);
            this._container.addChild(this._cardsScreen.View);
         }
         return this._cardsScreen;
      }
      
      public function get Shop() : UIShop
      {
         if(!(this._shopScreen is UIShop))
         {
            this._shopScreen = new UIShop(ExternalLoader.Instance.GetNewInstance("ShopScreenAsset","shopscreen.swf") as MovieClip);
            this._container.addChild(this._shopScreen.View);
         }
         return this._shopScreen;
      }
      
      public function get Code() : UICodeScreen
      {
         if(!(this._codeScreen is UICodeScreen))
         {
            this._codeScreen = new UICodeScreen(ExternalLoader.Instance.GetNewInstance("CodeScreenAsset","codescreen.swf") as MovieClip);
            this._container.addChild(this._codeScreen.View);
         }
         return this._codeScreen;
      }
   }
}

class SingletonBlocker
{
   
   public function SingletonBlocker()
   {
      super();
   }
}
