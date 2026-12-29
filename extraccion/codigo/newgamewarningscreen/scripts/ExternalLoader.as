package
{
   import flash.display.Loader;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.net.URLRequest;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   
   public class ExternalLoader extends EventDispatcher
   {
      
      public static const LOAD_COMPLETE:String = "LoadComplete";
      
      public static const LOAD_CANCELED:String = "LoadCanceled";
      
      private static var _instance:ExternalLoader = new ExternalLoader();
      
      private var _loaders:Dictionary = new Dictionary(true);
      
      private var _singletons:Dictionary = new Dictionary(true);
      
      private var _currentLoadersExternalInfo:Array = null;
      
      private var _currentLoaderIdx:int = -1;
      
      private var _currentTotalExternalsize:Number = 0;
      
      private var _currentLoadersizePct:Number = 0;
      
      public function ExternalLoader()
      {
         super();
      }
      
      public static function get Instance() : ExternalLoader
      {
         return _instance;
      }
      
      public function Load(param1:Array, param2:Array = null) : void
      {
         var _loc5_:String = null;
         var _loc6_:Number = NaN;
         this._currentLoadersExternalInfo = new Array();
         var _loc3_:int = 0;
         var _loc4_:int = int(param1.length);
         _loc3_ = 0;
         while(_loc3_ < _loc4_)
         {
            _loc5_ = param1[_loc3_] as String;
            this._loaders[_loc5_] = new Loader();
            _loc6_ = 100;
            if(Boolean(param2) && Boolean(param2[_loc3_]) && !isNaN(param2[_loc3_]))
            {
               _loc6_ = Number(param2[_loc3_]);
            }
            else
            {
               _loc6_ = Config.getValue("filesize_" + _loc5_);
               if(isNaN(_loc6_))
               {
                  _loc6_ = 100;
               }
            }
            this._currentLoadersExternalInfo.push(new LoaderExternalInfo(_loc5_,_loc6_));
            _loc3_++;
         }
         this._currentTotalExternalsize = 0;
         _loc3_ = int(this._currentLoadersExternalInfo.length);
         while(--_loc3_ >= 0)
         {
            this._currentTotalExternalsize += (this._currentLoadersExternalInfo[_loc3_] as LoaderExternalInfo).size;
         }
         Debugger.Log("Total external size: " + this._currentTotalExternalsize + "...");
         this._currentLoaderIdx = 0;
         this.LoadCurrentLoader();
      }
      
      private function LoadCurrentLoader() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:String = null;
         var _loc3_:Loader = null;
         var _loc4_:URLRequest = null;
         if(this._currentLoaderIdx < this._currentLoadersExternalInfo.length)
         {
            _loc1_ = (this._currentLoadersExternalInfo[this._currentLoaderIdx] as LoaderExternalInfo).size;
            this._currentLoadersizePct = _loc1_ * 100 / this._currentTotalExternalsize;
            _loc2_ = (this._currentLoadersExternalInfo[this._currentLoaderIdx] as LoaderExternalInfo).path;
            _loc3_ = this._loaders[_loc2_] as Loader;
            Debugger.Log("Loading " + _loc2_ + "...");
            _loc4_ = new URLRequest(GameContext.BasePath + _loc2_);
            _loc3_.contentLoaderInfo.addEventListener(Event.COMPLETE,this.MoveToNextLoader,false,0,true);
            _loc3_.load(_loc4_);
         }
         else
         {
            dispatchEvent(new Event(LOAD_COMPLETE));
         }
      }
      
      private function MoveToNextLoader(param1:Event) : void
      {
         if(Boolean(param1) && Boolean(param1.currentTarget))
         {
            param1.currentTarget.removeEventListener(Event.COMPLETE,this.MoveToNextLoader);
         }
         ++this._currentLoaderIdx;
         this.LoadCurrentLoader();
      }
      
      public function GetLoadedPercent() : Number
      {
         if(this._currentLoaderIdx < 0)
         {
            return 0;
         }
         if(this.loadComplete)
         {
            return 100;
         }
         var _loc1_:Number = 0;
         var _loc2_:int = 0;
         while(_loc2_ < this._currentLoaderIdx)
         {
            _loc1_ += (this._currentLoadersExternalInfo[_loc2_] as LoaderExternalInfo).size;
            _loc2_++;
         }
         var _loc3_:Number = 100 * _loc1_ / this._currentTotalExternalsize;
         var _loc4_:String = (this._currentLoadersExternalInfo[this._currentLoaderIdx] as LoaderExternalInfo).path;
         var _loc5_:Loader = this._loaders[_loc4_] as Loader;
         var _loc6_:Number = _loc5_.contentLoaderInfo.bytesLoaded / _loc5_.contentLoaderInfo.bytesTotal * this._currentLoadersizePct;
         if(!isNaN(_loc6_))
         {
            _loc3_ += _loc6_;
         }
         return _loc3_;
      }
      
      public function GetLoader(param1:String) : Loader
      {
         return this._loaders[param1];
      }
      
      public function GetNewInstance(param1:String, param2:String = null) : Object
      {
         Debugger.Log("Get New Instance: " + param1 + " in " + param2);
         var _loc3_:Class = this.GetApplicationDomain(param2).getDefinition(param1) as Class;
         return new _loc3_();
      }
      
      public function GetSingleton(param1:String, param2:String = null) : Object
      {
         if(!this._singletons[param2])
         {
            this._singletons[param2] = new Dictionary(true);
         }
         var _loc3_:Dictionary = this._singletons[param2] as Dictionary;
         if(!_loc3_[param1])
         {
            _loc3_[param1] = this.GetNewInstance(param1,param2);
         }
         return _loc3_[param1];
      }
      
      public function GetClass(param1:String, param2:String = null) : Class
      {
         return this.GetApplicationDomain(param2).getDefinition(param1) as Class;
      }
      
      private function GetApplicationDomain(param1:String = null) : ApplicationDomain
      {
         var _loc3_:Loader = null;
         var _loc2_:ApplicationDomain = null;
         if(param1)
         {
            _loc3_ = this._loaders[param1];
            if(Boolean(_loc3_) && Boolean(_loc3_.contentLoaderInfo))
            {
               _loc2_ = _loc3_.contentLoaderInfo.applicationDomain;
            }
         }
         if(!_loc2_ is ApplicationDomain)
         {
            _loc2_ = ApplicationDomain.currentDomain;
         }
         return _loc2_;
      }
      
      public function IsLoaded(param1:String) : Boolean
      {
         return Boolean(this._loaders[param1]) && !this.IsCurrentlyBeingLoaded(param1);
      }
      
      private function IsCurrentlyBeingLoaded(param1:String) : Boolean
      {
         return Boolean(this._currentLoadersExternalInfo) && this._currentLoadersExternalInfo[this._currentLoaderIdx] is LoaderExternalInfo && (this._currentLoadersExternalInfo[this._currentLoaderIdx] as LoaderExternalInfo).path == param1;
      }
      
      public function get loadComplete() : Boolean
      {
         return !this._currentLoadersExternalInfo || this._currentLoaderIdx >= this._currentLoadersExternalInfo.length;
      }
      
      public function CancelLoad(param1:String) : void
      {
         Debugger.Log("CancelLoad " + param1 + " ... ");
         var _loc2_:Loader = this._loaders[param1] as Loader;
         if(!_loc2_)
         {
            return;
         }
         if(Boolean(_loc2_.contentLoaderInfo) && _loc2_.contentLoaderInfo.bytesTotal > 0)
         {
            _loc2_.contentLoaderInfo.removeEventListener(Event.COMPLETE,this.MoveToNextLoader);
            _loc2_.close();
         }
         delete this._loaders[param1];
      }
      
      public function CancelCurrentLoads() : void
      {
         var _loc1_:* = 0;
         dispatchEvent(new Event(LOAD_CANCELED));
         if(this._currentLoadersExternalInfo)
         {
            _loc1_ = int(this._currentLoadersExternalInfo.length - 1);
            while(_loc1_ >= this._currentLoaderIdx)
            {
               this.CancelLoad((this._currentLoadersExternalInfo[_loc1_] as LoaderExternalInfo).path);
               _loc1_--;
            }
         }
      }
   }
}

class LoaderExternalInfo
{
   
   private var _path:String = "";
   
   private var _size:Number = 100;
   
   public function LoaderExternalInfo(param1:*, param2:*)
   {
      super();
      this._path = param1;
      this._size = param2;
   }
   
   public function get path() : String
   {
      return this._path;
   }
   
   public function get size() : Number
   {
      return this._size;
   }
}
